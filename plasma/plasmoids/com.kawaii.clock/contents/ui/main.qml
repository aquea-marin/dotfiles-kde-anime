import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: "NoBackground"

    P5Support.DataSource {
        id: timeSource
        engine: "time"
        connectedSources: ["Local"]
        interval: 1000
    }
    readonly property date now: timeSource.data.Local ? timeSource.data.Local.DateTime : new Date()

    fullRepresentation: Item {
        implicitWidth: col.implicitWidth + 20
        implicitHeight: col.implicitHeight + 10

        ColumnLayout {
            id: col
            anchors.centerIn: parent
            spacing: 2

            // Día en inglés recortado por la mitad inferior
            Item {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: dayText.paintedWidth
                Layout.preferredHeight: Math.round(dayText.paintedHeight * 0.52)
                clip: true
                Text {
                    id: dayText
                    text: Qt.formatDate(root.now, "dddd").toUpperCase()
                    color: Kirigami.Theme.textColor
                    opacity: 0.75
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                    font.letterSpacing: 6
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 14
                Text {
                    text: Qt.formatTime(root.now, "HH:mm")
                    color: Kirigami.Theme.textColor
                    font.pixelSize: 72
                    font.weight: Font.Light
                }
                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 0
                    Text {
                        text: Qt.formatDate(root.now, "dd MMM yyyy")
                        color: Kirigami.Theme.textColor
                        opacity: 0.9
                        font.pixelSize: 20
                        font.weight: Font.Medium
                    }
                    Text {
                        text: Qt.formatTime(root.now, "hh:mm AP")
                        color: Kirigami.Theme.textColor
                        opacity: 0.6
                        font.pixelSize: 14
                        font.letterSpacing: 1
                    }
                }
            }
        }
    }
}
