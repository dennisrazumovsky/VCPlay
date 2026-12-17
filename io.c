/*
 * Copyright (c) 2011 Alex Hornung <alex@alexhornung.com>.
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions
 * are met:
 *
 * 1. Redistributions of source code must retain the above copyright
 *    notice, this list of conditions and the following disclaimer.
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in
 *    the documentation and/or other materials provided with the
 *    distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
 * ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
 * LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
 * FOR A PARTICULAR PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL THE
 * COPYRIGHT HOLDERS OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
 * INCIDENTAL, SPECIAL, EXEMPLARY OR CONSEQUENTIAL DAMAGES (INCLUDING,
 * BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
 * LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED
 * AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
 * OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT
 * OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
 * SUCH DAMAGE.
 */

#include <sys/types.h>
#if defined(__DragonFly__)
#include <sys/diskslice.h>
#elif defined(__linux__)
#include <linux/fs.h>
#include <sys/ioctl.h>
#endif
#include <sys/stat.h>
#include <sys/uio.h>
#include <sys/select.h>
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <termios.h>
#include <unistd.h>
#include <signal.h>

#include "vcplay.h"

void *
read_to_safe_mem(const char *file, off_t offset, size_t *sz)
{
	void *mem = NULL;
	ssize_t r = 0;
	int fd;

	if ((fd = open(file, O_RDONLY)) < 0) {
		vc_log(1, "Error opening file %s\n", file);
		return NULL;
	}

	if ((mem = alloc_safe_mem(*sz)) == NULL) {
		vc_log(1, "Error allocating memory\n");
		goto out;
	}

	if ((lseek(fd, offset, (offset >= 0) ? SEEK_SET : SEEK_END) < 0)) {
		vc_log(1, "Error seeking on file %s\n", file);
		goto m_err;
	}

	if ((r = read(fd, mem, *sz)) <= 0) {
		vc_log(1, "Error reading from file %s\n", file);
		goto m_err;
	}

out:
	*sz = r;
	close(fd);
	return mem;
	/* NOT REACHED */

m_err:
	free_safe_mem(mem);
	close(fd);
	return NULL;
}

static size_t get_random_total_bytes = 0;
static size_t get_random_read_bytes = 0;


float
get_random_read_progress(void)
{
	return (get_random_total_bytes == 0) ? 0.0 :
	       (1.0 * get_random_read_bytes) /
	       (1.0 * get_random_total_bytes) * 100.0;
}

static
void
get_random_summary(void)
{
	float pct_done = get_random_read_progress();

	vc_log(0, "Gathering true randomness, %.0f%% done.\n", pct_done);
}

int
get_random(unsigned char *buf, size_t len, int weak)
{
	int fd;
	ssize_t r;
	size_t rd = 0;
	size_t sz;
	struct timespec ts = { .tv_sec = 0, .tv_nsec = 10000000 };      /* 10 ms */


	if ((fd = open((weak) ? "/dev/urandom" : "/dev/random", O_RDONLY)) < 0) {
		vc_log(1, "Error opening /dev/random\n");
		return -1;
	}

	summary_fn = get_random_summary;
	get_random_total_bytes = len;
	vc_internal_state = STATE_GET_RANDOM;

	/* Get random data in 16-byte chunks */
	sz = 16;
	while (rd < len) {
		get_random_read_bytes = rd;

		if ((len - rd) < sz) {
			sz = (len - rd);
		}

		if ((r = read(fd, buf+rd, sz)) < 0) {
			vc_log(1, "Error reading from /dev/random(%d): %s\n",
			    fd, strerror(errno));
			close(fd);
			summary_fn = NULL;
			vc_internal_state = STATE_UNKNOWN;
			return -1;
		}
		rd += r;
		nanosleep(&ts, NULL);
	}

	close(fd);
	summary_fn = NULL;

	vc_internal_state = STATE_UNKNOWN;
	return 0;
}

static disksz_t secure_erase_total_bytes = 0;
static disksz_t secure_erase_erased_bytes = 0;

float
get_secure_erase_progress(void)
{
	return (secure_erase_total_bytes == 0) ? 0.0 :
	       (1.0 * secure_erase_erased_bytes) /
	       (1.0 * secure_erase_total_bytes) * 100.0;
}

static
void
secure_erase_summary(void)
{
	float pct_done = get_secure_erase_progress();
	vc_log(0, "Securely erasing, %.0f%% done.\n", pct_done);
}

int
secure_erase(const char *dev, disksz_t bytes, size_t blksz)
{
	size_t erased = 0;
	int fd_rand, fd;
	char buf[ERASE_BUFFER_SIZE];
	ssize_t r, w;
	size_t sz;

	if (blksz > MAX_BLKSZ) {
		vc_log(1, "blksz > MAX_BLKSZ\n");
		return -1;
	}

	if ((fd_rand = open("/dev/urandom", O_RDONLY)) < 0) {
		vc_log(1, "Error opening /dev/urandom\n");
		return -1;
	}

	if ((fd = open(dev, O_WRONLY)) < 0) {
		close(fd_rand);
		vc_log(1, "Error opening %s\n", dev);
		return -1;
	}

	summary_fn = secure_erase_summary;
	secure_erase_total_bytes = bytes;

	vc_internal_state = STATE_ERASE;

	sz = ERASE_BUFFER_SIZE;
	while (erased < bytes) {
		secure_erase_erased_bytes = erased;
		/* Switch to block size when not much is remaining */
		if ((bytes - erased) <= ERASE_BUFFER_SIZE) {
			sz = blksz;
		}

		if ((r = read(fd_rand, buf, sz)) < 0) {
			vc_log(1, "Error reading from /dev/urandom\n");
			close(fd);
			close(fd_rand);
			summary_fn = NULL;
			vc_internal_state = STATE_UNKNOWN;
			return -1;
		}

		if (r < (ssize_t)blksz) {
			continue;
		}

		if ((w = write(fd, buf, r)) < 0) {
			vc_log(1, "Error writing to %s\n", dev);
			close(fd);
			close(fd_rand);
			summary_fn = NULL;
			vc_internal_state = STATE_UNKNOWN;
			return -1;
		}

		erased += (size_t)w;
	}

	close(fd);
	close(fd_rand);

	summary_fn = NULL;

	vc_internal_state = STATE_UNKNOWN;
	return 0;
}

#if defined(__DragonFly__)
int
get_disk_info(const char *dev, disksz_t *blocks, size_t *bsize)
{
	struct partinfo pinfo;
	int fd;

	if ((fd = open(dev, O_RDONLY)) < 0) {
		vc_log(1, "Error opening %s\n", dev);
		return -1;
	}

	memset(&pinfo, 0, sizeof(struct partinfo));

	if (ioctl(fd, DIOCGPART, &pinfo) < 0) {
		close(fd);
		return -1;
	}

	*blocks = (disksz_t)pinfo.media_blocks;
	*bsize = pinfo.media_blksize;

	close(fd);
	return 0;
}
#elif defined(__linux__)
int
get_disk_info(const char *dev, disksz_t *blocks, size_t *bsize)
{
	uint64_t nbytes;
	int blocksz;
	int fd;

	if ((fd = open(dev, O_RDONLY)) < 0) {
		vc_log(1, "Error opening %s\n", dev);
		return -1;
	}

	if ((ioctl(fd, BLKSSZGET, &blocksz)) < 0) {
		close(fd);
		return -1;
	}

	if ((ioctl(fd, BLKGETSIZE64, &nbytes)) < 0) {
		close(fd);
		return -1;
	}

	*blocks = (disksz_t)(nbytes / blocksz);
	*bsize = (size_t)(blocksz);

	close(fd);
	return 0;
}
#endif

int
write_to_disk(const char *dev, off_t offset, size_t blksz, void *mem,
    size_t bytes)
{
	unsigned char *mem_buf = NULL;
	ssize_t w;
	size_t sz;
	off_t internal_off;
	int fd;

	/* Align to block sizes */
	internal_off = offset % blksz;
#ifdef DEBUG
	printf("offset: %" PRIu64 ", internal offset: %" PRIu64 "\n",
	    (uint64_t)offset, (uint64_t)internal_off);
#endif
	offset = (offset/blksz) * blksz;

	if ((internal_off + bytes) > blksz) {
		vc_log(1, "This should never happen: internal_off + bytes > "
		    "blksz (write_to_disk)\n");
		return -1;
	}

	if ((bytes < blksz) || (internal_off != 0)) {
		sz = blksz;
		if ((mem_buf = read_to_safe_mem(dev, offset, &sz)) == NULL) {
			vc_log(1, "Error buffering data on "
			    "write_to_disk(%s)\n", dev);
			return -1;
		}

		memcpy(mem_buf + internal_off, mem, bytes);
	}

	if ((fd = open(dev, O_WRONLY)) < 0) {
		vc_log(1, "Error opening device %s\n", dev);
		return -1;
	}

	if ((lseek(fd, offset, (offset >= 0) ? SEEK_SET : SEEK_END) < 0)) {
		vc_log(1, "Error seeking on device %s\n", dev);
		close(fd);
		return -1;
	}

	if ((w = write(fd, (mem_buf != NULL) ? mem_buf : mem, bytes)) <= 0) {
		vc_log(1, "Error writing to device %s\n", dev);
		close(fd);
		return -1;
	}

	close(fd);

	if (mem_buf != NULL) {
		free_safe_mem(mem_buf);
	}
	return 0;
}


int
write_to_file(const char *file, void *mem, size_t bytes)
{
	int fd;
	ssize_t w;

	if ((fd = open(file, O_WRONLY | O_CREAT, S_IRUSR | S_IWUSR)) < 0) {
		vc_log(1, "Error opening file %s\n", file);
		return -1;
	}

	if ((w = write(fd, mem, bytes)) < 0) {
		vc_log(1, "Error writing to file %s\n", file);
		close(fd);
		return -1;
	}

	close(fd);
	return 0;
}


static struct termios termios_old;
static int tty_fd;

static void sigint_termios(int sa)
{
	tcsetattr(tty_fd, TCSAFLUSH, &termios_old);
	exit(sa);
}

/*
 * Shows a prompt for a PIM or passphrase. On a terminal, it hides what
 * is typed and saves the previous Ctrl+C handler for later.
 * Returns 1 for terminal input, 0 for other input, or -1 on error.
 */
static int
begin_hidden_input(const char *prompt, struct sigaction *old_act)
{
	struct termios termios_new;
	struct sigaction act;
	int fd = STDIN_FILENO;
	int is_tty = isatty(fd);

	if (is_tty == 0) {
		errno = 0;
	}

	/* If input is being provided by something which is not a terminal, don't
	 * change the settings. */
	if (is_tty) {
		/* Save these settings so the terminal can be restored later. */
		if (tcgetattr(fd, &termios_old) == -1) {
			return -1;
		}
		memcpy(&termios_new, &termios_old, sizeof(termios_new));
		termios_new.c_lflag &= ~ECHO;

		act.sa_handler = sigint_termios;
		act.sa_flags   = SA_RESETHAND;
		sigemptyset(&act.sa_mask);

		tty_fd = fd;
		/* Ctrl+C must restore the terminal when a prompt is canceled. */
		if (sigaction(SIGINT, &act, old_act) == -1) {
			return -1;
		}

		if (tcsetattr(fd, TCSAFLUSH, &termios_new) == -1) {
			/* Put the old Ctrl+C handler back if hiding input fails. */
			sigaction(SIGINT, old_act, NULL);
			return -1;
		}
	}

	fputs(prompt, stdout);
	fflush(stdout);
	return is_tty;
}

/*
 * After a terminal prompt, restores the previous settings and Ctrl+C
 * handler and moves the cursor to the next line.
 * Unread keystrokes are cleared so the next prompt starts fresh.
 * With a pipe, the remaining input stays available for the next read.
 */
static void
end_hidden_input(int is_tty, const struct sigaction *old_act)
{
	if (is_tty) {
		tcsetattr(STDIN_FILENO, TCSAFLUSH, &termios_old);
		putchar('\n');
		sigaction(SIGINT, old_act, NULL);
	}
}

/*
 * Appends a digit to the PIM built so far. Adding '3' to 12 gives 123.
 * Returns -1 if the input is invalid or the result exceeds the limit.
 */
static int
pim_add_digit(int pim, char c)
{
	if (pim < 0 || c < '0' || c > '9') {
		return -1;
	}
	pim = pim * 10 + (c - '0');
	if (pim > MAX_PIM_VALUE) {
		return -1;
	}
	return pim;
}

/*
 * Reads a PIM from the command line or prompts when value is NULL.
 * Enter on an empty line selects the default PIM. A mistyped number
 * brings up the prompt again. Returns the PIM, or -1 if an argument
 * is invalid or the input cannot be read.
 */
int
get_pim(const char *value)
{
	struct sigaction old_act;
	int pim, is_tty;
	ssize_t n;
	char c;

	/* Start from zero on each attempt, including a retry at the prompt. */
	do {
		pim = 0;
		/* A value from the command line can be checked immediately. */
		if (value != NULL) {
			/* An empty argument is invalid. Zero must be explicit here. */
			if (*value == '\0') {
				pim = -1;
			}
			/* Check each digit until the number becomes invalid or ends. */
			while (*value != '\0' && pim >= 0) {
				pim = pim_add_digit(pim, *value++);
			}
		} else {
			/* With no value, prompt for the PIM with terminal echo off. */
			is_tty = begin_hidden_input("PIM: ", &old_act);
			if (is_tty < 0) {
				/* A terminal setup error prevents hidden input. */
				perror("Could not read PIM");
				return -1;
			}
			/*
			 * Read the whole line even after a typo so a retry starts
			 * fresh. With a pipe, the following password stays available
			 * for the next read.
			 */
			while ((n = read(STDIN_FILENO, &c, 1)) == 1 && c != '\n') {
				pim = pim_add_digit(pim, c);
			}
			end_hidden_input(is_tty, &old_act);
			if (n != 1) {
				/* A closed input or read error ends the request. */
				fprintf(stderr, "Could not read PIM.\n");
				return -1;
			}
		}
		/* An empty reply leaves zero, the default PIM. */
		if (pim >= 0) {
			return pim;
		}
		/* A bad reply can be retried. A bad argument fails the command. */
		fprintf(stderr, "PIM must be a decimal integer between 0 and %d.\n",
		    MAX_PIM_VALUE);
	} while (value == NULL);

	return -1;
}

int
read_passphrase(const char *prompt, char *pass, size_t passlen, size_t bufsz, time_t timeout)
{
	struct timeval to;
	fd_set fds;
	ssize_t n;
	int fd = STDIN_FILENO, r = 0, nready, is_tty;
	struct sigaction old_act;

	memset(pass, 0, bufsz);
	is_tty = begin_hidden_input(prompt, &old_act);
	if (is_tty < 0) {
		/*
		 * Return the terminal setup error so the caller can stop the
		 * operation before a passphrase is read.
		 */
		return errno;
	}

	if (timeout > 0) {
		memset(&to, 0, sizeof(to));
		to.tv_sec = timeout;

		FD_ZERO(&fds);
		FD_SET(fd, &fds);
		nready = select(fd + 1, &fds, NULL, NULL, &to);
		if (nready <= 0) {
			r = EINTR;
			goto out;
		}
	}

	/* Stop at the end of this reply so the next one stays available. */
	size_t length = 0;
	char c;
	while ((n = read(fd, &c, 1)) == 1 && c != '\n') {
		if (length < bufsz - 1) {
			pass[length++] = c;
		}
	}
	if (n < 0 || (n == 0 && length == 0)) {
		r = EIO;
		goto out;
	}

	/* Warn about passphrase trimming */
	if (strlen(pass) > MAX_PASSSZ) {
		vc_log(0, "WARNING: Passphrase is being trimmed to %zu "
		    "characters, discarding rest.\n", passlen);
	}

	/* Cut off after passlen characters */
	pass[passlen] = '\0';

out:
	end_hidden_input(is_tty, &old_act);
	return r;
}
