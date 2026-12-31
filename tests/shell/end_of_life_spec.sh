# shellcheck shell=sh

Describe '-E distribution end-of-life check'
  Include "$(bootstrap_functions __check_end_of_life_versions)"

  BS_TRUE=1
  BS_FALSE=0
  _SKIP_EOL_CHECK=$BS_FALSE

  echoerror() { echo "error: $*" >&2; }
  echowarn() { echo "warn: $*"; }

  Describe 'end-of-life releases'
    Parameters
      debian 11 0
      ubuntu 22 10
    End

    It "rejects $1 $2.$3 by default"
      DISTRO_NAME_L=$1
      DISTRO_MAJOR_VERSION=$2
      DISTRO_MINOR_VERSION=$3
      When run __check_end_of_life_versions
      The status should eq 1
      The stderr should include 'End of life distributions are not supported'
    End

    It "warns and continues on $1 $2.$3 with -E"
      DISTRO_NAME_L=$1
      DISTRO_MAJOR_VERSION=$2
      DISTRO_MINOR_VERSION=$3
      _SKIP_EOL_CHECK=$BS_TRUE
      When run __check_end_of_life_versions
      The status should be success
      The output should include 'Skipping the distribution end-of-life check'
      The stderr should eq ''
    End
  End

  It 'accepts Debian 12 without a warning by default'
    DISTRO_NAME_L=debian
    DISTRO_MAJOR_VERSION=12
    When run __check_end_of_life_versions
    The status should be success
    The output should eq ''
    The stderr should eq ''
  End
End
