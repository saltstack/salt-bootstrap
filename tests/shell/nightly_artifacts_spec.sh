# shellcheck shell=sh

Describe 'nightly package selection'
  Include "$(bootstrap_functions __select_nightly_artifacts)"

  setup() {
    listing=$(mktemp)
    printf '%s\n' '{"children":[
      {"uri":"/salt-common_3008.5+99.gabc_amd64.deb","folder":false},
      {"uri":"/salt-minion_3008.5+99.gabc_amd64.deb","folder":false},
      {"uri":"/salt-common_3008.5+100.gdef_amd64.deb","folder":false},
      {"uri":"/salt-minion_3008.5+100.gdef_amd64.deb","folder":false},
      {"uri":"/salt-common_3008.5+101.gfff_amd64.deb","folder":false},
      {"uri":"/salt-minion_3008.5+101.gfff_arm64.deb","folder":false},
      {"uri":"/salt-3008.5+100.gdef-0.x86_64.rpm","folder":false},
      {"uri":"/salt-minion-3008.5+100.gdef-0.x86_64.rpm","folder":false},
      {"uri":"/salt-3008.5+100.gdef-1.x86_64.rpm","folder":false},
      {"uri":"/salt-minion-3008.5+101.gfff-0.x86_64.rpm","folder":false},
      {"uri":"/salt-3008.5+100.gdef-py3-arm64.pkg","folder":false},
      {"uri":"/salt-3008.5+101.gfff-py3-x86_64.pkg","folder":false},
      {"uri":"/salt-3008.5+100.gdef-onedir-linux-arm64.tar.xz","folder":false},
      {"uri":"/salt-3008.5+101.gfff-onedir-macos-arm64.tar.xz","folder":false}
    ]}' > "$listing"
  }
  cleanup() { rm -f -- "$listing"; }
  Before 'setup'
  After 'cleanup'

  It 'chooses the newest complete build for the requested architecture'
    When call __select_nightly_artifacts "$listing" 3008 deb amd64 salt-common salt-minion
    The line 1 of output should eq 'salt-common_3008.5+100.gdef_amd64.deb'
    The line 2 of output should eq 'salt-minion_3008.5+100.gdef_amd64.deb'
  End

  It 'fails if no build contains every requested package'
    When call __select_nightly_artifacts "$listing" 3008 deb amd64 salt-common salt-minion salt-proxy
    The status should be failure
    The output should be blank
  End

  It 'chooses RPMs with the same build and package release'
    When call __select_nightly_artifacts "$listing" 3008 rpm x86_64 salt salt-minion
    The line 1 of output should eq 'salt-3008.5+100.gdef-0.x86_64.rpm'
    The line 2 of output should eq 'salt-minion-3008.5+100.gdef-0.x86_64.rpm'
  End

  It 'selects a native macOS package for the requested architecture'
    When call __select_nightly_artifacts "$listing" 3008 macos arm64
    The output should eq 'salt-3008.5+100.gdef-py3-arm64.pkg'
  End

  It 'selects a Linux tarball, ignoring tarballs for other platforms'
    When call __select_nightly_artifacts "$listing" 3008 onedir arm64
    The output should eq 'salt-3008.5+100.gdef-onedir-linux-arm64.tar.xz'
  End
End
