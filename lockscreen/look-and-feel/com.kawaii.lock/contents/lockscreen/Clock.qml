/*
  Kawaii lock clock - big digital time + date, slightly "cut" day (lower half hidden)
*/
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root
    spacing: Kirigami.Units.largeSpacing

    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

    property date now: new Date()
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // Día recortado a la mitad (estilo pedido: "MONDAY" cortado abajo)
    Item {
        id: dayClip
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: dayText.paintedWidth
        Layout.preferredHeight: Math.round(dayText.paintedHeight * 0.52)
        clip: true

        Text {
            id: dayText
            text: Qt.formatDate(root.now, "dddd").toLocaleUpperCase()
            color: Kirigami.Theme.textColor
            opacity: 0.78
            font.family: Kirigami.Theme.defaultFont.family
            font.weight: Font.DemiBold
            font.pixelSize: 28
            font.letterSpacing: 6
            style: root.softwareRendering ? Text.Outline : Text.Normal
            styleColor: root.softwareRendering ? Kirigami.Theme.backgroundColor : "transparent"
        }
    }

    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Kirigami.Units.largeSpacing

        // Reloj digital grande
        Text {
            id: timeText
            text: Qt.formatTime(root.now, "HH:mm")
            color: Kirigami.Theme.textColor
            font.family: Kirigami.Theme.defaultFont.family
            font.weight: Font.Light
            font.pixelSize: 112
            style: root.softwareRendering ? Text.Outline : Text.Normal
            styleColor: root.softwareRendering ? Kirigami.Theme.backgroundColor : "transparent"
        }

        // Hora/fecha al lado del reloj
        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 2
            Text {
                text: Qt.formatDate(root.now, "dd MMM yyyy")
                color: Kirigami.Theme.textColor
                opacity: 0.92
                font.pixelSize: 24
                font.weight: Font.Medium
            }
            Text {
                text: Qt.formatTime(root.now, "hh:mm ap")
                color: Kirigami.Theme.textColor
                opacity: 0.65
                font.pixelSize: 18
                font.letterSpacing: 2
            }
        }
    }
}
