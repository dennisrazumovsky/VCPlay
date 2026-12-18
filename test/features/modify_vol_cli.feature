@cmdline
Feature: Command line volume modification

  Scenario: Simple volume #1 (change passphrase, pos)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase     | test             |
      | pbkdf_prf      | SHA512           |
      | cipher         | AES-256-XTS      |
    And I modify volume tmpvol1 using the following settings:
      | passphrase     | test             |
      | new_passphrase | new              |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase     | new              |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase     | new              |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 19968   | aes-xts-plain64       | 256       | 256           |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | SHA512            |
      | PBKDF2 iterations  | 1000              |
      | Cipher             | AES-256-XTS       |
      | Key Length         | 512 bits          |
      | Sector size        | 512               |
      | Volume size        | 19968 sectors     |
      | IV offset          | 256 sectors       |
      | Block offset       | 256 sectors       |

  Scenario: Simple volume #1 (change PBKDF PRF)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase     | test             |
      | pbkdf_prf      | SHA512           |
      | cipher         | AES-256-XTS      |
    And I modify volume tmpvol1 using the following settings:
      | passphrase     | test             |
      | new_passphrase | test             |
      | new_pbkdf_prf  | whirlpool        |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase     | test             |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase     | test             |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 19968   | aes-xts-plain64       | 256       | 256           |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | whirlpool         |
      | PBKDF2 iterations  | 1000              |
      | Cipher             | AES-256-XTS       |
      | Key Length         | 512 bits          |
      | Sector size        | 512               |
      | Volume size        | 19968 sectors     |
      | IV offset          | 256 sectors       |
      | Block offset       | 256 sectors       |

  Scenario: Cascade volume #1 (change passphrase)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase     | test                             |
      | pbkdf_prf      | whirlpool                        |
      | cipher         | AES-256-XTS,SERPENT-256-XTS      |
    And I modify volume tmpvol1 using the following settings:
      | passphrase     | test             |
      | new_passphrase | new              |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase     | new              |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase     | new              |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test.0  | 0       | 19968   | serpent-xts-plain64   | 256       | 256           |
      | vcplay_test    | 0       | 19968   | aes-xts-plain64       | 256       | 0             |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | whirlpool                   |
      | PBKDF2 iterations  | 1000                        |
      | Cipher             | AES-256-XTS,SERPENT-256-XTS |
      | Key Length         | 1024 bits                   |
      | Sector size        | 512                         |
      | Volume size        | 19968 sectors               |
      | IV offset          | 256 sectors                 |
      | Block offset       | 256 sectors                 |

  Scenario: Hidden volume #1 (change passphrase)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | test                             |
      | pbkdf_prf         | whirlpool                        |
      | cipher            | TWOFISH-256-XTS                  |
      | create_hidden     | yes                              |
      | hidden_mb         | 2                                |
      | keyfiles_hidden   | key.2                            |
      | pbkdf_prf_hidden  | RIPEMD160                        |
      | cipher_hidden     | SERPENT-256-XTS                  |
    And I modify volume tmpvol1 using the following settings:
      | prompt_skipped | true              |
      | keyfiles       | key.2             |
      | new_passphrase | new_hidden        |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase     | test             |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase     | test             |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 19968   | twofish-xts-plain64   | 256       | 256           |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | whirlpool                   |
      | PBKDF2 iterations  | 1000                        |
      | Cipher             | TWOFISH-256-XTS             |
      | Key Length         | 512 bits                    |
      | Sector size        | 512                         |
      | Volume size        | 19968 sectors               |
      | IV offset          | 256 sectors                 |
      | Block offset       | 256 sectors                 |

  Scenario: Hidden volume #2 (change passphrase, keyfiles)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | test                             |
      | pbkdf_prf         | whirlpool                        |
      | cipher            | TWOFISH-256-XTS                  |
      | create_hidden     | yes                              |
      | hidden_mb         | 2                                |
      | keyfiles_hidden   | key.2                            |
      | pbkdf_prf_hidden  | RIPEMD160                        |
      | cipher_hidden     | SERPENT-256-XTS                  |
    And I modify volume tmpvol1 using the following settings:
      | keyfiles       | key.2             |
      | prompt_skipped | yes               |
      | new_passphrase | new_hidden        |
      | new_keyfiles   | key.1, key.2      |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase        | new_hidden     |
      | keyfiles          | key.1, key.2   |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase        | new_hidden     |
      | keyfiles          | key.1, key.2   |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 4096    | serpent-xts-plain64   | 16128     | 16128         |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | RIPEMD160                   |
      | PBKDF2 iterations  | 2000                        |
      | Cipher             | SERPENT-256-XTS             |
      | Key Length         | 512 bits                    |
      | Sector size        | 512                         |
      | Volume size        | 4096 sectors                |
      | IV offset          | 16128 sectors               |
      | Block offset       | 16128 sectors               |

  Scenario: Hidden volume #3 (change keyfiles, PBKDF PRF)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | test                             |
      | pbkdf_prf         | whirlpool                        |
      | cipher            | TWOFISH-256-XTS                  |
      | create_hidden     | yes                              |
      | hidden_mb         | 2                                |
      | keyfiles_hidden   | key.2                            |
      | pbkdf_prf_hidden  | RIPEMD160                        |
      | cipher_hidden     | SERPENT-256-XTS                  |
    And I modify volume tmpvol1 using the following settings:
      | keyfiles       | key.2             |
      | new_keyfiles   | key.1, key.2      |
      | new_pbkdf_prf  | SHA512            |
      | prompt_skipped | yes               |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | keyfiles          | key.1, key.2   |
      | prompt_skipped    | yes            |
    And I request information about volume tmpvol1 using the following settings:
      | keyfiles          | key.1, key.2   |
      | prompt_skipped    | yes            |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 4096    | serpent-xts-plain64   | 16128     | 16128         |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | SHA512                      |
      | PBKDF2 iterations  | 1000                        |
      | Cipher             | SERPENT-256-XTS             |
      | Key Length         | 512 bits                    |
      | Sector size        | 512                         |
      | Volume size        | 4096 sectors                |
      | IV offset          | 16128 sectors               |
      | Block offset       | 16128 sectors               |

  Scenario: Hidden volume #4 (restore from backup, outer)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | test                             |
      | pbkdf_prf         | whirlpool                        |
      | cipher            | TWOFISH-256-XTS                  |
      | create_hidden     | yes                              |
      | hidden_mb         | 2                                |
      | keyfiles_hidden   | key.2                            |
      | pbkdf_prf_hidden  | RIPEMD160                        |
      | cipher_hidden     | SERPENT-256-XTS                  |
    And I corrupt sector 0 of volume tmpvol1
    And I modify volume tmpvol1 by restoring from the backup header using the following settings:
      | passphrase     | test             |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | passphrase     | test             |
    And I request information about volume tmpvol1 using the following settings:
      | passphrase     | test             |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 19968   | twofish-xts-plain64   | 256       | 256           |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | whirlpool                   |
      | PBKDF2 iterations  | 1000                        |
      | Cipher             | TWOFISH-256-XTS             |
      | Key Length         | 512 bits                    |
      | Sector size        | 512                         |
      | Volume size        | 19968 sectors               |
      | IV offset          | 256 sectors                 |
      | Block offset       | 256 sectors                 |

  Scenario: Hidden volume #5 (restore from backup, hidden)
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | test                             |
      | pbkdf_prf         | whirlpool                        |
      | cipher            | TWOFISH-256-XTS                  |
      | create_hidden     | yes                              |
      | hidden_mb         | 2                                |
      | keyfiles_hidden   | key.2                            |
      | pbkdf_prf_hidden  | RIPEMD160                        |
      | cipher_hidden     | SERPENT-256-XTS                  |
    And I corrupt sector 128 of volume tmpvol1
    And I modify volume tmpvol1 by restoring from the backup header using the following settings:
      | keyfiles          | key.2          |
      | prompt_skipped    | yes            |
    And I map volume tmpvol1 as vcplay_test using the following settings:
      | keyfiles          | key.2          |
      | prompt_skipped    | yes            |
    And I request information about volume tmpvol1 using the following settings:
      | keyfiles          | key.2          |
      | prompt_skipped    | yes            |
    Then I expect dmsetup to have the following tables:
      | name           | begin   | end     | algo                  | offset    | iv_offset     |
      | vcplay_test    | 0       | 4096    | serpent-xts-plain64   | 16128     | 16128         |
    And I expect vcplay to report the following:
      | PBKDF2 PRF         | RIPEMD160                   |
      | PBKDF2 iterations  | 2000                        |
      | Cipher             | SERPENT-256-XTS             |
      | Key Length         | 512 bits                    |
      | Sector size        | 512                         |
      | Volume size        | 4096 sectors                |
      | IV offset          | 16128 sectors               |
      | Block offset       | 16128 sectors               |

  Scenario: Keep the VeraCrypt PIM when changing the passphrase, keyfiles and PRF
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase | test      |
      | pbkdf_prf  | SHA512-VC |
      | pim        | 486       |
    When I modify volume tmpvol1 using the following settings:
      | passphrase     | test      |
      | pim            | 486       |
      | new_passphrase | new       |
      | new_keyfiles   | key.1     |
      | new_pbkdf_prf  | SHA256-VC |
    Then I expect vcplay to succeed
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | new   |
      | keyfiles   | key.1 |
      | pim        | 486   |
    Then I expect vcplay to report the following:
      | PBKDF2 PRF        | SHA256-VC |
      | PBKDF2 iterations | 501000    |
    When I corrupt sector 0 of volume tmpvol1
    And I modify volume tmpvol1 by restoring from the backup header using the following settings:
      | passphrase | new   |
      | keyfiles   | key.1 |
      | pim        | 486   |
    Then I expect vcplay to succeed
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | new   |
      | keyfiles   | key.1 |
      | pim        | 486   |
    Then I expect vcplay to report the following:
      | PBKDF2 PRF        | SHA256-VC |
      | PBKDF2 iterations | 501000    |

  Scenario Outline: Change the VeraCrypt PIM and keep or replace the passphrase
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase | test  |
      | keyfiles   | key.1 |
      | pim        | 486   |
    When I modify volume tmpvol1 using the following settings:
      | passphrase     | test             |
      | keyfiles       | key.1            |
      | pim            | 486              |
      | new_passphrase | <new_passphrase> |
      | new_pim        | 487              |
    Then I expect vcplay to succeed
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | <new_passphrase> |
      | keyfiles   | key.1            |
      | pim        | 486              |
    Then I expect vcplay to fail
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | <new_passphrase> |
      | keyfiles   | key.1            |
      | pim        | 487              |
    Then I expect vcplay to report the following:
      | PBKDF2 iterations | 502000 |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | <new_passphrase> |
      | keyfiles   | key.1            |
      | pim        | 487              |
      | use_backup | yes              |
    Then I expect vcplay to report the following:
      | PBKDF2 iterations | 502000 |

    Examples:
      | new_passphrase |
      | test           |
      | changed        |

  Scenario: Warn when lowering the PIM of outer and hidden VeraCrypt volumes
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase        | outer-volume-test-password  |
      | pbkdf_prf         | SHA512-VC                   |
      | pim               | 486                         |
      | create_hidden     | yes                         |
      | hidden_mb         | 2                           |
      | passphrase_hidden | hidden-volume-test-password |
      | pim_hidden        | 487                         |
    Then I expect vcplay to succeed
    When I modify volume tmpvol1 using the following settings:
      | passphrase     | outer-volume-test-password |
      | new_passphrase | outer-volume-test-password |
      | pim            | 486                        |
      | new_pim        | 484                        |
    Then I expect vcplay to succeed
    And I expect 1 low PIM warning
    When I modify volume tmpvol1 using the following settings:
      | passphrase     | hidden-volume-test-password |
      | new_passphrase | hidden-volume-test-password |
      | pim            | 487                         |
      | new_pim        | 483                         |
    Then I expect vcplay to succeed
    And I expect 1 low PIM warning
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | outer-volume-test-password |
      | pim        | 484                        |
    Then I expect vcplay to report the following:
      | PBKDF2 iterations | 499000 |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | hidden-volume-test-password |
      | pim        | 483                         |
    Then I expect vcplay to report the following:
      | PBKDF2 iterations | 498000 |

  Scenario: Reject a new PIM on a TrueCrypt volume even when a VeraCrypt PRF is requested
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase | test   |
      | pbkdf_prf  | SHA512 |
    When I modify volume tmpvol1 using the following settings:
      | passphrase    | test      |
      | new_pbkdf_prf | SHA512-VC |
      | new_pim       | 486       |
    Then I expect vcplay to fail
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | test |
    Then I expect vcplay to report the following:
      | Signature | TRUE |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | test |
      | use_backup | yes  |
    Then I expect vcplay to report the following:
      | Signature | TRUE |

  Scenario: Refuse to convert a Camellia volume to TrueCrypt
    Given I create a volume tmpvol1 of size 10M with the following parameters:
      | passphrase | test             |
      | pbkdf_prf  | SHA512-VC        |
      | cipher     | CAMELLIA-256-XTS |
    And I expect vcplay to succeed
    When I modify volume tmpvol1 using the following settings:
      | passphrase     | test   |
      | new_passphrase | test   |
      | new_pbkdf_prf  | SHA512 |
    Then I expect vcplay to fail
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | test |
    Then I expect vcplay to report the following:
      | Signature | VERA |
    When I request information about volume tmpvol1 using the following settings:
      | passphrase | test |
      | use_backup | yes  |
    Then I expect vcplay to report the following:
      | Signature | VERA |
