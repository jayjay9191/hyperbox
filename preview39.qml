import QtQuick
import Hyperbox
import Hyperbox.Ui
Rectangle {
    id: root
    color: Theme.canvas
    property bool busy: !body.ready
    readonly property bool dark: Theme.canvas.r < 0.5
    readonly property string url: "https://example.com/" + "monitoring1234567890".repeat(6)
    HtmlBody {
        id: body
        x: 30
        y: 26
        width: 600
        html: "<!doctype html><style>html{width:100%!important}body{margin:0;overflow-wrap:break-word!important;"
            + "font:16px/22px sans-serif;color:" + (root.dark ? "#f1f3f7" : "#182033") + "}a{color:"
            + (root.dark ? "#86bbff" : "#1455b0") + "}</style>"
            + "<h3>Monitoring alert</h3><p>Response time exceeded the threshold at 09:41.</p>"
            + "<table><tr><td><a href='" + root.url + "'>" + root.url + "</a></td></tr></table>"
            + "<table><tr><td>Receipt</td><td>" + "7".repeat(110) + "</td></tr></table>"
            + "<table><tr><td>" + "Service has recovered. No action is required. ".repeat(8) + "</td>"
            + "<td><a href='https://example.com/out' style='display:inline-block;padding:10px 20px'>Unsubscribe</a></td></tr></table>"
    }
}
