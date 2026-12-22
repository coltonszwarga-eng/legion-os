// Home screen for Quickshell. DRAFT, untested.
// Opens on demand with Super+H (`qs -c home`) and quits when you pick something or press Esc,
// so nothing runs while it is closed.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
  PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "#14171c"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    SystemClock { id: clock; precision: SystemClock.Minutes }

    property var items: [
      { name: "Claude",         desc: "Chat in its own browser window", keys: "Super + C",         featured: true, cmd: ["browser", "--new-window", "https://claude.ai/new"] },
      { name: "Claude Code",    desc: "Work on code in a terminal",     keys: "Super + Shift + C", featured: true, cmd: ["foot", "-e", "claude"] },
      { name: "Voice command",  desc: "Say what to open",               keys: "Super + M",         cmd: ["voice-cmd"] },
      { name: "Terminal",       desc: "Command line",                   keys: "Super + Return",    cmd: ["foot"] },
      { name: "Browser",        desc: "Web",                            keys: "Super + B",         cmd: ["browser"] },
      { name: "Files",          desc: "Browse folders",                 keys: "Super + E",         cmd: ["thunar"] },
      { name: "Lock screen",    desc: "Lock and dim",                   keys: "Super + L",         cmd: ["loginctl", "lock-session"] },
      { name: "Power mode",     desc: "Eco, balanced or performance",   keys: "Super + P",         cmd: ["power-mode", "cycle"] }
    ]
    property string query: ""
    property var shown: {
      var q = query.trim().toLowerCase()
      var list = items.filter(function (i) { return q === "" || i.name.toLowerCase().indexOf(q) >= 0 })
      if (q !== "") list.unshift({ name: "Ask Claude", desc: "\u201c" + query.trim() + "\u201d", keys: "Enter", featured: true,
                                    cmd: ["browser", "--new-window", "https://claude.ai/new?q=" + encodeURIComponent(query.trim())] })
      return list
    }
    function launch(item) { Quickshell.execDetached(item.cmd); Qt.quit() }

    Column {
      anchors.horizontalCenter: parent.horizontalCenter
      y: 56
      width: Math.min(640, parent.width - 48)
      spacing: 24

      Column {
        anchors.horizontalCenter: parent.horizontalCenter
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(clock.date, "hh:mm"); color: "#d5d9e0"; font.pixelSize: 72; font.weight: Font.Light; font.family: "Inter" }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(clock.date, "dddd, MMMM d"); color: "#9aa1b2"; font.pixelSize: 15; font.family: "Inter" }
      }

      Rectangle {
        width: parent.width; height: 56; radius: 14; color: "#1b1f26"; border.color: "#2a2f38"
        TextInput {
          id: field
          anchors.fill: parent; anchors.margins: 18
          verticalAlignment: TextInput.AlignVCenter
          color: "#d5d9e0"; font.pixelSize: 17; font.family: "Inter"
          focus: true
          onTextChanged: win.query = text
          Keys.onEscapePressed: Qt.quit()
          Keys.onReturnPressed: if (win.shown.length > 0) win.launch(win.shown[0])
          Text { visible: field.text === ""; text: "Search, or type a question for Claude"; color: "#9aa1b2"; font: field.font }
        }
      }

      Repeater {
        model: win.shown
        delegate: Rectangle {
          width: parent.width; height: 60; radius: 12
          color: modelData.featured ? "#1f2a27" : "#1b1f26"
          border.color: modelData.featured ? "#8fb5a8" : "#2a2f38"
          Column {
            anchors.left: parent.left; anchors.leftMargin: 18; anchors.verticalCenter: parent.verticalCenter
            Text { text: modelData.name; color: "#d5d9e0"; font.pixelSize: 15; font.family: "Inter"; font.weight: modelData.featured ? Font.DemiBold : Font.Normal }
            Text { text: modelData.desc; color: modelData.featured ? "#a9c9bd" : "#9aa1b2"; font.pixelSize: 13; font.family: "Inter" }
          }
          Text { anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter
                 text: modelData.keys; color: modelData.featured ? "#a9c9bd" : "#9aa1b2"; font.pixelSize: 13; font.family: "monospace" }
          MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.launch(modelData) }
        }
      }
    }
  }
}
