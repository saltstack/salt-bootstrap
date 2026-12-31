# shellcheck shell=sh

Describe 'Photon OS Git dependencies'
  Include "$(bootstrap_functions install_vmware_photon_os_git_deps __tdnf_install_noinput)"

  _PY_EXE=mock_python
  _PY_MAJOR_VERSION=3
  _MINIMUM_SETUPTOOLS_VERSION=65.6.3
  _MAXIMUM_SETUPTOOLS_VERSION=69.0
  _TEMP_CONFIG_DIR=/tmp

  echodebug() { :; }
  __check_command_exists() { :; }
  __git_clone_and_checkout() { :; }
  tdnf() { echo "tdnf $*"; }
  mock_python() { echo "python $*"; }

  It 'requests Expat and Python together before running pip on Photon 5'
    DISTRO_MAJOR_VERSION=5
    When call install_vmware_photon_os_git_deps
    The status should be success
    The line 1 of output should include ' python3-devel '
    The line 1 of output should include ' expat-devel'
    The line 2 of output should include 'python -m pip install'
  End

  It 'keeps the existing Tornado dependency on Photon 4'
    DISTRO_MAJOR_VERSION=4
    When call install_vmware_photon_os_git_deps
    The status should be success
    The line 1 of output should include ' python3-tornado'
    The line 1 of output should not include ' expat-devel'
  End
End
