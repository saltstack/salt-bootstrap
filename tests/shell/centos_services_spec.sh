# shellcheck shell=sh

Describe 'CentOS and derivative service management'
  # Redirect absolute paths in the extracted functions so the tests never
  # touch the host's init scripts or run the real systemctl.
  service_functions() {
    src=$(bootstrap_functions install_centos_check_services install_centos_restart_daemons)
    sed -e 's|/etc/init.d/|${SHELLSPEC_WORKDIR}/|g' \
        -e 's|/usr/bin/systemctl|systemctl|g' "$src" > "$src.mock"
    echo "$src.mock"
  }
  Include "$(service_functions)"

  BS_TRUE=1
  BS_FALSE=0
  _INSTALL_MASTER=$BS_FALSE
  _INSTALL_MINION=$BS_TRUE
  _INSTALL_SYNDIC=$BS_FALSE
  _START_DAEMONS=$BS_TRUE
  _SYSTEMD_FUNCTIONAL=$BS_TRUE

  __check_services_systemd() { echo "systemd check $1"; }
  __check_services_sysvinit() { echo "sysv check $1"; }
  systemctl() { echo "systemctl $*"; }
  service() { echo "service $*"; }

  check_and_restart() {
    install_centos_check_services && install_centos_restart_daemons
  }

  It 'uses systemd even when the RPM also installs an init script'
    : > "$SHELLSPEC_WORKDIR/salt-minion"
    When call check_and_restart
    The status should be success
    The line 1 of output should eq 'systemd check salt-minion'
    The line 2 of output should eq 'systemctl start salt-minion.service'
  End

  It 'uses the init script when systemd is unavailable'
    : > "$SHELLSPEC_WORKDIR/salt-minion"
    _SYSTEMD_FUNCTIONAL=$BS_FALSE
    When call check_and_restart
    The status should be success
    The line 1 of output should eq 'sysv check salt-minion'
    The line 2 of output should eq 'service salt-minion start'
  End

  It 'skips daemon startup with -X'
    _START_DAEMONS=$BS_FALSE
    When call install_centos_restart_daemons
    The status should be success
    The output should eq ''
  End
End
