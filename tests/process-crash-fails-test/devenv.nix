{ config, ... }:

let
  markerDir = "${config.devenv.state}/process-crash-fails-test";
in
{
  process.manager.implementation = "native";

  # No readiness probe, so startup only waits for the launch. The process
  # crashes once enterTest tells it to, after startup has already passed.
  processes.crasher = {
    exec = ''
      while ! test -f ${markerDir}/crash; do sleep 0.1; done
      echo "CRASHER_EXITING"
      exit 1
    '';
    restart.on = "never";
  };

  enterTest = ''
    mkdir -p ${markerDir}
    touch ${markerDir}/crash

    for _ in $(seq 1 100); do
      if devenv processes status crasher | grep -q "^Phase: *exited$"; then
        echo "CRASHER_EXITED"
        break
      fi
      sleep 0.1
    done
  '';
}
