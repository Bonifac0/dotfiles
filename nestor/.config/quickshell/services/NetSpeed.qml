pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Live network throughput (download/upload bytes per second), sampled from /proc/net/dev every 2 s.
Singleton {
    id: root

    property real rxRate: 0
    property real txRate: 0
    readonly property string rxText: formatRate(rxRate)
    readonly property string txText: formatRate(txRate)

    property real prevRx: -1
    property real prevTx: -1
    property double prevTime: 0

    function formatRate(bps) {
        if (bps < 1024)
            return Math.round(bps) + "B/s";
        if (bps < 1024 * 1024)
            return Math.round(bps / 1024) + "K/s";
        if (bps < 1024 * 1024 * 1024)
            return (bps / (1024 * 1024)).toFixed(1) + "M/s";
        return (bps / (1024 * 1024 * 1024)).toFixed(1) + "G/s";
    }

    function sample() {
        netDev.reload();
        const lines = netDev.text().split("\n");
        let rx = 0;
        let tx = 0;
        for (let i = 2; i < lines.length; i++) {
            const line = lines[i].trim();
            if (line === "")
                continue;
            const colon = line.indexOf(":");
            if (colon < 0)
                continue;
            const iface = line.slice(0, colon).trim();
            if (iface === "lo")
                continue;
            const fields = line.slice(colon + 1).trim().split(/\s+/);
            if (fields.length < 9)
                continue;
            rx += Number(fields[0]) || 0;
            tx += Number(fields[8]) || 0;
        }
        const now = Date.now();
        if (root.prevRx >= 0 && now > root.prevTime) {
            const dt = (now - root.prevTime) / 1000;
            root.rxRate = Math.max(0, (rx - root.prevRx) / dt);
            root.txRate = Math.max(0, (tx - root.prevTx) / dt);
        }
        root.prevRx = rx;
        root.prevTx = tx;
        root.prevTime = now;
    }

    FileView {
        id: netDev
        path: "/proc/net/dev"
        blockLoading: true
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.sample()
    }
}
