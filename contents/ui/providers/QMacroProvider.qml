import QtQuick 2.15
import org.kde.plasma.plasma5support 2.0 as P5Support
import org.kde.plasma.plasmoid 2.0

Item {
    id: root
    visible: false

    property var devices: []
    property bool enabledByConfig: Plasmoid.configuration.enableBluezIntegration
    property bool polling: false
    readonly property string command: "python3 '" + Qt.resolvedUrl("../../bin/read_qmacro_devices").toString().slice(7).replace(/'/g, "'\\''") + "'"

    function refresh() {
        if (!enabledByConfig || polling)
            return
        polling = true
        reader.connectSource(command)
    }

    onEnabledByConfigChanged: {
        if (enabledByConfig)
            refresh()
        else
            devices = []
    }

    P5Support.DataSource {
        id: reader
        engine: "executable"
        interval: 0

        onNewData: (source, data) => {
            disconnectSource(source)
            root.polling = false
            if (!root.enabledByConfig)
                return
            try {
                const readings = JSON.parse(data.stdout || "[]")
                root.devices = readings.map(reading => ({
                    name: reading.name,
                    serial: reading.serial,
                    percentage: reading.percentage,
                    charging: reading.charging,
                    type: "gamepad",
                    batteries: [],
                    icon: "input-gamepad",
                    connectionType: 2,
                    source: "bluez"
                }))
            } catch (error) {
                root.devices = []
            }
        }
    }

    Timer {
        interval: 60000
        running: root.enabledByConfig
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
