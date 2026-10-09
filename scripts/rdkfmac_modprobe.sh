#! /bin/sh

ONEWIFI_TESTSUITE_TMPFILE="/tmp/onewifi_testsuite_configured"
ONEWIFI_SIM_CLI_COUNT="`syscfg get onewifi_suite_sim_cli_count`"
action=$1
temp_max_sim_clients=3

rdkfmac_is_loaded() {
    lsmod | grep -q '^rdkfmac[[:space:]]'
}

ONEWIFI_TESTSUITE_WAIT_SECS=40
wait_for_testsuite_cfg() {
    i=0
    while [ "$i" -lt "$ONEWIFI_TESTSUITE_WAIT_SECS" ]; do
        ONEWIFI_TESTSUITE_CFG="`syscfg get onewifi_testsuite`"
        if [ -n "$ONEWIFI_TESTSUITE_CFG" ]; then
            return 0
        fi
        i=`expr "$i" + 1`
        sleep 1
    done
    ONEWIFI_TESTSUITE_CFG="`syscfg get onewifi_testsuite`"
    return 1
}

if [ "$action" = "start" ]; then
    wait_for_testsuite_cfg
    if [ "$ONEWIFI_TESTSUITE_CFG" != "true" ]; then
        echo "Exiting the script..."
        exit 0
    fi

    if [[ "$ONEWIFI_SIM_CLI_COUNT" =~ ^[0-9]+$ ]]; then
        if [ "$ONEWIFI_SIM_CLI_COUNT" -ge 1 ] && [ "$ONEWIFI_SIM_CLI_COUNT" -le 300 ]; then
            temp_max_sim_clients=$ONEWIFI_SIM_CLI_COUNT
        fi
    fi

    echo "Starting Test Suite with max clients $temp_max_sim_clients.."
    if ! rdkfmac_is_loaded; then
        modprobe rdkfmac max_sim_clients=$temp_max_sim_clients
    fi
    ifconfig nl_msg_mon0 up
    ifconfig hwsim0 up
    cci &
    touch $ONEWIFI_TESTSUITE_TMPFILE
elif [ "$action" = "stop" ]; then
    echo "Stopping Test Suite.."
    ifconfig -a | grep wlan | cut -d ' ' -f 1 | while IFS= read -r line; do
        ifconfig "$line" down
    done
    ifconfig nl_msg_mon0 down 2>/dev/null
    ifconfig hwsim0 down 2>/dev/null
    killall cci 2>/dev/null
    rm -rf "$ONEWIFI_TESTSUITE_TMPFILE"
    # Only unload if loaded, so stop is a no-op (exit 0) when the suite never started
    if rdkfmac_is_loaded; then
        rmmod rdkfmac
    fi
    exit 0
fi