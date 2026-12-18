@cmdline
Feature: Command line info/map using VeraCrypt volumes

  Scenario: Map volume in test_sha512.vc
    Given I map volume test_sha512.vc as vcplay_test using the following settings:
      | passphrase         | testtesttest       |
    And I request information about mapped volume vcplay_test
    Then I expect dmsetup to have the following tables:
      | name           | begin      | end         | algo                 | offset     | iv_offset    | key                                                                                                                              |
      | vcplay_test    | 0          | 512         | aes-xts-plain64      | 256        | 256          | 267ee31a19240a058a60b229fe44d51b715ed41b5bb97b4970ed64fff0e5bd7b1efc9e3de24ba65232d97d5705c04612506254912b7d23310e5000cc524aacb0 |
    And I expect vcplay to report the following:
      | Cipher             | AES-256-XTS                                 |
      | Key Length         | 512 bits                                    |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Map volume in test_sha512.vc with PIM 485
    Given I map volume test_sha512.vc as vcplay_test using the following settings:
      | passphrase         | testtesttest       |
      | pim                | 485                |
    And I request information about mapped volume vcplay_test
    Then I expect dmsetup to have the following tables:
      | name           | begin      | end         | algo                 | offset     | iv_offset    | key                                                                                                                              |
      | vcplay_test    | 0          | 512         | aes-xts-plain64      | 256        | 256          | 267ee31a19240a058a60b229fe44d51b715ed41b5bb97b4970ed64fff0e5bd7b1efc9e3de24ba65232d97d5705c04612506254912b7d23310e5000cc524aacb0 |
    And I expect vcplay to report the following:
      | Cipher             | AES-256-XTS                                 |
      | Key Length         | 512 bits                                    |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Info about volume test_sha512.vc
    Given I request information about volume test_sha512.vc using the following settings:
      | passphrase         | testtesttest       |
    And I expect vcplay to report the following:
      | Cipher             | AES-256-XTS                                 |
      | PBKDF2 PRF         | SHA512-VC                                   |
      | Key Length         | 512 bits                                    |
      | Signature          | VERA                                        |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Info about volume test_sha512.vc with PIM 485
    Given I request information about volume test_sha512.vc using the following settings:
      | passphrase         | testtesttest       |
      | pim                | 485                |
    Then I expect 0 low PIM warnings
    And I expect vcplay to report the following:
      | Cipher             | AES-256-XTS                                 |
      | PBKDF2 PRF         | SHA512-VC                                   |
      | PBKDF2 iterations  | 500000                                      |
      | Key Length         | 512 bits                                    |
      | Signature          | VERA                                        |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Info about volume test_whirlpool.vc
    Given I request information about volume test_whirlpool.vc using the following settings:
      | passphrase         | testtest       |
    And I expect vcplay to report the following:
      | Cipher             | TWOFISH-256-XTS                             |
      | PBKDF2 PRF         | whirlpool-VC                                |
      | Key Length         | 512 bits                                    |
      | Signature          | VERA                                        |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Info about volume test_whirlpool.vc with PIM 485
    Given I request information about volume test_whirlpool.vc using the following settings:
      | passphrase         | testtest       |
      | pim                | 485            |
    And I expect vcplay to report the following:
      | Cipher             | TWOFISH-256-XTS                             |
      | PBKDF2 PRF         | whirlpool-VC                                |
      | PBKDF2 iterations  | 500000                                      |
      | Key Length         | 512 bits                                    |
      | Signature          | VERA                                        |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Info about volume test_sha256.vc
    Given I request information about volume test_sha256.vc using the following settings:
      | passphrase         | testtest       |
    And I expect vcplay to report the following:
      | Cipher             | TWOFISH-256-XTS,AES-256-XTS                 |
      | PBKDF2 PRF         | SHA256-VC                                   |
      | Key Length         | 1024 bits                                   |
      | Signature          | VERA                                        |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario: Info about volume test_sha256.vc with PIM 485
    Given I request information about volume test_sha256.vc using the following settings:
      | passphrase         | testtest       |
      | pim                | 485            |
    And I expect vcplay to report the following:
      | Cipher             | TWOFISH-256-XTS,AES-256-XTS                 |
      | PBKDF2 PRF         | SHA256-VC                                   |
      | PBKDF2 iterations  | 500000                                      |
      | Key Length         | 1024 bits                                   |
      | Signature          | VERA                                        |
      | Volume size        | 512 sectors                                 |
      | IV offset          | 256 sectors                                 |
      | Block offset       | 256 sectors                                 |

  Scenario Outline: Read a VeraCrypt-created BLAKE2s volume
    Given I request information about volume <image> using the following settings:
      | passphrase | <passphrase> |
      | pim        | <pim>        |
    Then I expect vcplay to succeed
    And I expect vcplay to report the following:
      | PBKDF2 PRF        | BLAKE2s-256-VC |
      | PBKDF2 iterations | <iterations>   |
      | Signature         | VERA           |
    When I request information about volume <image> using the following settings:
      | passphrase | <passphrase> |
      | pim        | <pim>        |
      | use_backup | yes          |
    Then I expect vcplay to succeed
    And I expect vcplay to report the following:
      | PBKDF2 PRF        | BLAKE2s-256-VC |
      | PBKDF2 iterations | <iterations>   |
      | Signature         | VERA           |

    Examples:
      | image                  | passphrase                 | pim | iterations |
      | test_blake2s.vc        | vcplay-blake2s-outer-test  | 486 | 501000     |
      | test_hidden_blake2s.vc | vcplay-blake2s-outer-test  | 0   | 500000     |
      | test_hidden_blake2s.vc | vcplay-blake2s-hidden-test | 486 | 501000     |

  Scenario: Map a VeraCrypt Camellia volume
    Given I map volume test_camellia.vc as vcplay_test using the following settings:
      | passphrase | test |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name        | begin | end | algo                 | offset | iv_offset |
      | vcplay_test | 0     | 512 | camellia-xts-plain64 | 256    | 256       |
    When I request information about mapped volume vcplay_test
    Then I expect vcplay to report the following:
      | Cipher      | CAMELLIA-256-XTS |
      | Key Length  | 512 bits         |
      | Volume size | 512 sectors      |

  Scenario: Map a VeraCrypt Camellia-Serpent volume
    Given I map volume test_camellia_serpent.vc as vcplay_test using the following settings:
      | passphrase | test |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name          | begin | end | algo                 | offset | iv_offset |
      | vcplay_test.0 | 0     | 512 | camellia-xts-plain64 | 256    | 256       |
      | vcplay_test   | 0     | 512 | serpent-xts-plain64  | 256    | 0         |
    When I request information about mapped volume vcplay_test
    Then I expect vcplay to report the following:
      | Cipher      | SERPENT-256-XTS,CAMELLIA-256-XTS |
      | Key Length  | 1024 bits                       |
      | Volume size | 512 sectors                     |

  Scenario: Map a hidden VeraCrypt Camellia-Serpent volume
    Given I map volume test_camellia_serpent_hidden.vc as vcplay_test using the following settings:
      | passphrase | test1 |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name          | begin | end | algo                 | offset | iv_offset |
      | vcplay_test.0 | 0     | 462 | camellia-xts-plain64 | 298    | 298       |
      | vcplay_test   | 0     | 462 | serpent-xts-plain64  | 298    | 0         |

  Scenario: Protect a hidden VeraCrypt Camellia-Serpent volume
    Given I map volume test_camellia_serpent_hidden.vc as vcplay_test using the following settings:
      | passphrase        | test  |
      | passphrase_hidden | test1 |
      | protect_hidden    | yes   |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name          | begin | end | algo                 | offset | iv_offset |
      | vcplay_test.0 | 0     | 42  | camellia-xts-plain64 | 256    | 256       |
      | vcplay_test   | 0     | 42  | serpent-xts-plain64  | 256    | 0         |

  Scenario: Reject an incorrect PIM for test_sha512.vc
    Given I request information about volume test_sha512.vc using the following settings:
      | passphrase         | testtesttest       |
      | pim                | 486                |
    Then I expect vcplay to fail

  Scenario: Refuse to map the outer volume when the hidden volume's custom PIM is omitted
    Given I map volume test_hidden_pim.vc as vcplay_test using the following settings:
      | passphrase        | outer-volume-test-password  |
      | passphrase_hidden | hidden-volume-test-password |
      | keyfiles_hidden   | key.1, key.2                |
      | protect_hidden    | yes                         |
      | pim               | 486                         |
    Then I expect vcplay to fail
    And I expect no mapping named vcplay_test

  Scenario: Protect the hidden volume with its own PIM
    Given I map volume test_hidden_pim.vc as vcplay_test using the following settings:
      | passphrase        | outer-volume-test-password  |
      | passphrase_hidden | hidden-volume-test-password |
      | keyfiles_hidden   | key.1, key.2                |
      | protect_hidden    | yes                         |
      | pim               | 486                         |
      | pim_hidden        | 487                         |
    Then I expect vcplay to succeed
    And I expect dmsetup to have the following tables:
      | name        | begin | end |
      | vcplay_test | 0     | 256 |
    When I request information about volume test_hidden_pim.vc using the following settings:
      | passphrase        | outer-volume-test-password  |
      | passphrase_hidden | hidden-volume-test-password |
      | keyfiles_hidden   | key.1, key.2                |
      | protect_hidden    | yes                         |
      | pim               | 486                         |
      | pim_hidden        | 487                         |
    Then I expect vcplay to succeed
    And I expect vcplay to report the following:
      | Volume size | 256 sectors |

  Scenario Outline: Refuse to map the outer volume with an incorrect <volume> PIM
    Given I map volume test_hidden_pim.vc as vcplay_test using the following settings:
      | passphrase        | outer-volume-test-password  |
      | passphrase_hidden | hidden-volume-test-password |
      | keyfiles_hidden   | key.1, key.2                |
      | protect_hidden    | yes                         |
      | pim               | <pim>                       |
      | pim_hidden        | <pim_hidden>                |
    Then I expect vcplay to fail
    And I expect no mapping named vcplay_test

    Examples:
      | volume | pim | pim_hidden |
      | hidden | 486 | 486        |
      | outer  | 487 | 487        |
