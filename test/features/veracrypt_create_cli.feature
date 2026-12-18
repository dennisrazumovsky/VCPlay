@cmdline
Feature: Command line VeraCrypt volume creation

  Scenario: Simple volume #1
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase     | testtest         |
      | pbkdf_prf      | SHA512-VC        |
      | cipher         | AES-256-XTS      |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase     | testtest         |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase     | testtest         |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 19968   | aes-xts-plain64       | 256       | 256           |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | SHA512-VC         |
      | PBKDF2 iterations  | 500000            |
      | Cipher             | AES-256-XTS       |
      | Key Length         | 512 bits          |
      | Signature          | VERA              |
      | Sector size        | 512               |
      | Volume size        | 19968 sectors     |
      | IV offset          | 256 sectors       |
      | Block offset       | 256 sectors       |

  Scenario: Create a 512 KiB VeraCrypt volume with Camellia-XTS
    Given I create a volume tmpvol1 of size 512K with the following parameters:
      | passphrase | test             |
      | pbkdf_prf  | SHA512-VC        |
      | cipher     | CAMELLIA-256-XTS |
    Then I expect vcplay to succeed
    And I expect volume tmpvol1 to match VeraCrypt volume test_camellia.vc with passphrase "test"

  Scenario: Create a 512 KiB VeraCrypt volume with the Camellia–Serpent cascade
    Given I create a volume tmpvol1 of size 512K with the following parameters:
      | passphrase | test                             |
      | pbkdf_prf  | SHA512-VC                        |
      | cipher     | SERPENT-256-XTS,CAMELLIA-256-XTS |
    Then I expect vcplay to succeed
    And I expect volume tmpvol1 to match VeraCrypt volume test_camellia_serpent.vc with passphrase "test"

  Scenario: Create a VeraCrypt hidden volume with BLAKE2s and a custom PIM
    Given I create a volume tmpvol1 of size 2M with the following parameters:
      | passphrase        | vcplay-blake2s-outer-test  |
      | pbkdf_prf         | BLAKE2s-256-VC             |
      | create_hidden     | yes                        |
      | hidden_mb         | 1                          |
      | passphrase_hidden | vcplay-blake2s-hidden-test |
      | pim_hidden        | 486                        |
    Then I expect vcplay to succeed
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | vcplay-blake2s-outer-test |
    Then I expect vcplay to succeed
    And I expect vcplay to report the following:
      | PBKDF2 PRF        | BLAKE2s-256-VC |
      | PBKDF2 iterations | 500000         |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | vcplay-blake2s-hidden-test |
      | pim        | 486                        |
      | use_backup | yes                        |
    Then I expect vcplay to succeed
    And I expect vcplay to report the following:
      | PBKDF2 PRF        | BLAKE2s-256-VC |
      | PBKDF2 iterations | 501000         |

  Scenario: Create a VeraCrypt volume with PIM 486
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase | testtest    |
      | pbkdf_prf  | SHA512-VC   |
      | cipher     | AES-256-XTS |
      | pim        | 486         |
    Then I expect vcplay to succeed
    When I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase | testtest |
      | pim        | 486      |
    Then I expect dmsetup to have the following tables:
      | name        | begin | end   | algo            | offset | iv_offset |
      | vcplay_test | 0     | 19968 | aes-xts-plain64 | 256    | 256       |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | testtest |
      | pim        | 486      |
    Then I expect vcplay to report the following:
      | PBKDF2 iterations | 501000 |
      | Signature         | VERA  |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | testtest |
      | pim        | 486      |
      | use_backup | yes      |
    Then I expect vcplay to report the following:
      | PBKDF2 iterations | 501000 |
      | Signature         | VERA  |

  Scenario: Warn about a PIM below the VeraCrypt default
    Given I create a volume tmpvol1 of size 1M with the following parameters:
      | passphrase | testtest  |
      | pbkdf_prf  | SHA512-VC |
      | pim        | 484       |
    Then I expect vcplay to succeed
    And I expect 1 low PIM warning
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | testtest |
      | pim        | 484      |
    Then I expect vcplay to succeed
    And I expect 1 low PIM warning
    And I expect vcplay to report the following:
      | PBKDF2 iterations | 499000 |

  Scenario: Use the default hidden PIM when only the outer PIM is set
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | outer-volume-test-password  |
      | pim               | 486                         |
      | create_hidden     | yes                         |
      | hidden_mb         | 2                           |
      | passphrase_hidden | hidden-volume-test-password |
    Then I expect vcplay to succeed
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | hidden-volume-test-password |
    Then I expect vcplay to report the following:
      | PBKDF2 PRF        | SHA512-VC    |
      | PBKDF2 iterations | 500000       |
      | Volume size       | 4096 sectors |

  Scenario: Reject a custom PIM for a TrueCrypt volume
    Given I create a volume tmpvol1 of size 1M with the following parameters:
      | passphrase | testtest |
      | pbkdf_prf  | SHA512   |
      | pim        | 486      |
    Then I expect vcplay to fail

  Scenario: Reject --pim-hidden without --hidden
    Given I create a volume tmpvol1 of size 1M with the following parameters:
      | passphrase | testtest |
      | pim_hidden | 487      |
    Then I expect vcplay to fail
