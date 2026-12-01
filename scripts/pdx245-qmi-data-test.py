#!/usr/bin/env python3
# pdx245-qmi-data-test: a one-off diagnostic for the Xperia 1 VI (pdx245) port.
# Copyright (C) 2026 Störm (spoorun). GPL-3.0-or-later.
# Assisted-by: Claude Opus 5.5 (claude.ai)
#
# It asks the modem for one IPv4 data session the way ModemManager 1.24.2
# does (WDS client bound to the IPA data link, mux 1, then Start Network with
# an APN), with one difference: the WDS client is first bound to the given
# subscription (WDS Bind Subscription, libqmi 1.37 and later), as dmail does
# for its IMS bearer. It prints the client's subscription binding before and
# after, the outcome of Start Network and, on failure, the call end reasons.
# A session that comes up is stopped again at once. The client is released
# at the end. Nothing is stored in the modem, and no addresses are read.
#
# Usage (root, ModemManager may keep running; it goes through qmi-proxy):
#   pdx245-qmi-data-test.py SUBSCRIPTION APN [USER PASSWORD]
#   SUBSCRIPTION: 0 default, 1 primary, 2 secondary
#
# Based on libqmi's own Python example (examples/simple-tester-python) and on
# how qmicli opens a QRTR node (src/qmicli/qmicli.c), libqmi 1.38.0.

import sys

import gi

gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import GLib, Qmi, Qrtr  # noqa: E402

NODE = 0                 # the modem on QRTR
MUX_ID = 1               # the mux ModemManager uses for its first link
ENDPOINT_INTERFACE = 1   # embedded endpoint 1, as ModemManager and dmail use

loop = GLib.MainLoop()


def wait(start):
    """Run one asynchronous call to its end and return its result."""
    box = {}

    def done(_source, result, *_data):
        box['result'] = result
        loop.quit()

    start(done)
    loop.run()
    return box['result']


def say(text):
    print(text, flush=True)


def call_end_reasons(output):
    try:
        reason = output.get_call_end_reason()
        say('  call end reason: %s (%d)'
            % (Qmi.WdsCallEndReason.get_string(reason), int(reason)))
    except GLib.Error:
        pass
    try:
        rtype, reason = output.get_verbose_call_end_reason()
        say('  verbose call end reason: [%s] %s (%d,%d)'
            % (Qmi.WdsVerboseCallEndReasonType.get_string(rtype),
               Qmi.wds_verbose_call_end_reason_get_string(rtype, reason),
               int(rtype), reason))
    except GLib.Error:
        pass


def bound_subscription(client, when):
    try:
        out = client.get_bind_subscription_finish(
            wait(lambda cb: client.get_bind_subscription(None, 10, None, cb, None)))
        out.get_result()
        sub = out.get_subscription_id()
        say('subscription binding %s: %s (%d)'
            % (when, Qmi.SubscriptionType.get_string(sub), int(sub)))
    except GLib.Error as e:
        say('subscription binding %s: not readable: %s' % (when, e.message))


def run(sub, apn, user, password):
    bus = Qrtr.Bus.new_finish(wait(lambda cb: Qrtr.Bus.new(1000, None, cb, None)))
    node = bus.peek_node(NODE)
    if node is None:
        say('error: QRTR node %d not found' % NODE)
        return 1
    device = Qmi.Device.new_from_node_finish(
        wait(lambda cb: Qmi.Device.new_from_node(node, None, cb, None)))
    device.open_finish(wait(lambda cb: device.open(
        Qmi.DeviceOpenFlags.PROXY | Qmi.DeviceOpenFlags.AUTO, 15, None, cb, None)))
    client = device.allocate_client_finish(wait(lambda cb: device.allocate_client(
        Qmi.Service.WDS, Qmi.CID_NONE, 10, None, cb, None)))
    say('WDS client allocated')
    status = 1
    try:
        bound_subscription(client, 'before')

        inp = Qmi.MessageWdsBindMuxDataPortInput.new()
        inp.set_endpoint_info(Qmi.DataEndpointType.EMBEDDED, ENDPOINT_INTERFACE)
        inp.set_mux_id(MUX_ID)
        client.bind_mux_data_port_finish(wait(lambda cb: client.bind_mux_data_port(
            inp, 10, None, cb, None))).get_result()
        say('bound to mux %d (embedded endpoint %d)' % (MUX_ID, ENDPOINT_INTERFACE))

        inp = Qmi.MessageWdsBindSubscriptionInput.new()
        inp.set_subscription_id(Qmi.SubscriptionType(sub))
        client.bind_subscription_finish(wait(lambda cb: client.bind_subscription(
            inp, 10, None, cb, None))).get_result()
        say('bound to subscription %d' % sub)
        bound_subscription(client, 'after')

        inp = Qmi.MessageWdsSetIpFamilyInput.new()
        inp.set_preference(Qmi.WdsIpFamily.IPV4)
        client.set_ip_family_finish(wait(lambda cb: client.set_ip_family(
            inp, 10, None, cb, None))).get_result()
        say('IP family set to IPv4')

        inp = Qmi.MessageWdsStartNetworkInput.new()
        inp.set_apn(apn)
        if user:
            inp.set_authentication_preference(Qmi.WdsAuthentication.PAP)
            inp.set_username(user)
            inp.set_password(password)
        inp.set_ip_family_preference(Qmi.WdsIpFamily.IPV4)
        out = client.start_network_finish(wait(lambda cb: client.start_network(
            inp, 60, None, cb, None)))
        try:
            out.get_result()
        except GLib.Error as e:
            say('start network: FAILED: %s' % e.message)
            call_end_reasons(out)
            return 1

        handle = out.get_packet_data_handle()
        say('start network: CONNECTED (session handle %d)' % handle)
        status = 0

        inp = Qmi.MessageWdsStopNetworkInput.new()
        inp.set_packet_data_handle(handle)
        try:
            client.stop_network_finish(wait(lambda cb: client.stop_network(
                inp, 30, None, cb, None))).get_result()
            say('stop network: done')
        except GLib.Error as e:
            say('stop network: FAILED: %s' % e.message)
        return status
    except GLib.Error as e:
        say('error: %s' % e.message)
        return 1
    finally:
        try:
            device.release_client_finish(wait(lambda cb: device.release_client(
                client, Qmi.DeviceReleaseClientFlags.RELEASE_CID, 10, None, cb, None)))
            say('WDS client released')
        except GLib.Error as e:
            say('releasing the WDS client failed: %s' % e.message)
        try:
            device.close_finish(wait(lambda cb: device.close_async(10, None, cb, None)))
        except GLib.Error:
            pass


def main(argv):
    if len(argv) not in (3, 5) or argv[1] not in ('0', '1', '2'):
        sys.stderr.write('usage: %s SUBSCRIPTION(0|1|2) APN [USER PASSWORD]\n' % argv[0])
        return 2
    user = argv[3] if len(argv) == 5 else None
    password = argv[4] if len(argv) == 5 else None
    try:
        return run(int(argv[1]), argv[2], user, password)
    except GLib.Error as e:
        say('error: %s' % e.message)
        return 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
