import qs
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

// Shows the result of the OCR-translate snip (Super+Shift+U) on the Overlay layer,
// so it is readable over fullscreen games. Never takes keyboard focus.
// Fed by scripts/ocr/ocr-translate.sh via: qs -c ii ipc call ocrTranslate display <english> <german> <monitor>
Scope {
    id: root

    property string english: ""
    property string german: ""
    property bool shown: false
    property string monitorName: "" // monitor the snip was taken on; empty = focused monitor

    function show(english, german, monitorName) {
        root.english = english;
        root.german = german;
        root.monitorName = monitorName ?? "";
        root.shown = true;
        // ~5 s base + reading time, capped
        hideTimer.interval = Math.min(30000, Math.max(8000, 5000 + english.length * 60));
        hideTimer.restart();
    }

    Timer {
        id: hideTimer
        onTriggered: root.shown = false
    }

    IpcHandler {
        target: "ocrTranslate"
        function display(english: string, german: string, monitor: string): void {
            root.show(english, german, monitor);
        }
        function hide(): void {
            root.shown = false;
        }
    }

    PanelWindow {
        id: window
        visible: root.shown && !GlobalStates.screenLocked
        screen: Quickshell.screens.find(s => s.name === (root.monitorName || Hyprland.focusedMonitor?.name)) ?? null

        WlrLayershell.namespace: "quickshell:ocrTranslate"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusiveZone: 0

        anchors.top: true
        margins.top: 40
        color: "transparent"
        implicitWidth: Math.min(1100, (window.screen?.width ?? 1200) - 80)
        implicitHeight: card.implicitHeight + Appearance.sizes.elevationMargin * 2

        mask: Region {
            item: card
        }

        StyledRectangularShadow {
            target: card
        }

        Rectangle {
            id: card
            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
                topMargin: Appearance.sizes.elevationMargin
            }
            width: Math.min(parent.width - Appearance.sizes.elevationMargin * 2, content.implicitWidth + 40)
            implicitHeight: content.implicitHeight + 32
            radius: Appearance.rounding.windowRounding
            color: Appearance.colors.colLayer0
            border.width: 1
            border.color: Appearance.colors.colOutlineVariant

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: hideTimer.stop()
                onExited: hideTimer.restart()
                onClicked: root.shown = false
            }

            ColumnLayout {
                id: content
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 16
                    leftMargin: 20
                    rightMargin: 20
                }
                spacing: 8

                RowLayout {
                    spacing: 8
                    MaterialSymbol {
                        text: "translate"
                        iconSize: Appearance.font.pixelSize.larger
                        color: Appearance.colors.colSubtext
                    }
                    StyledText {
                        text: "DE → EN"
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colSubtext
                    }
                }
                StyledText {
                    Layout.fillWidth: true
                    Layout.maximumWidth: window.implicitWidth - 80
                    text: root.english
                    wrapMode: Text.Wrap
                    font.pixelSize: Appearance.font.pixelSize.huge
                    color: Appearance.colors.colOnLayer0
                }
                StyledText {
                    Layout.fillWidth: true
                    Layout.maximumWidth: window.implicitWidth - 80
                    text: root.german
                    wrapMode: Text.Wrap
                    font.pixelSize: Appearance.font.pixelSize.small
                    color: Appearance.colors.colSubtext
                }
            }
        }
    }
}
