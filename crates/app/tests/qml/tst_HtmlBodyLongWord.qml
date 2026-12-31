import QtQuick
import Hyperbox
import "../../../ui/tests/support"

// A long link in the text wraps (html.rs: `overflow-wrap: break-word`), so the page fits and keeps
// its full size: only a page that overflows the view is scaled down.
Item {
    id: test
    width: 760
    height: 600
    readonly property bool busy: driver.busy
    readonly property string url: "https://example.com/" + "a".repeat(560)
    readonly property string order: "ORDER" + "7".repeat(260)
    readonly property string reference: "8".repeat(48)
    readonly property string page: "<!doctype html><style>html{width:100%!important}body{margin:0;"
        + "overflow-wrap:break-word!important;font:16px sans-serif}</style><p>Open https://example.com/"
        + "a".repeat(300) + " to confirm.</p>"
        + "<table><tr><td><a href='" + url + "'>" + url + "</a></td></tr></table>"
        + "<table><tr><td>Order</td><td>" + order + "</td></tr></table>"
        + "<table><tr><td style='padding:0 120px'>" + reference + "</td></tr></table>"
        + "<table><tr><td>" + "Newsletter content ".repeat(35) + "</td>"
        + "<td><a href='https://example.com/out' style='display:inline-block;padding:10px 20px'>"
        + "Unsubscribe</a></td></tr></table>"

    HtmlBody {
        id: body
        width: 600
        html: test.page
    }
    function find(item, match) {
        if (!item) return null
        if (match(item)) return item
        for (const child of item.children) {
            const found = find(child, match)
            if (found) return found
        }
        return null
    }
    StepDriver {
        id: driver
        timeout: 8000
        steps: [
            { what: "the page shows", until: () => body.ready, then: () => {
                  const web = find(body, i => i.fitScale !== undefined)
                  const text = web.ops().filter(o => o.op === "text")
                  const content = text.map(o => o.text).join("")
                  if (!content.includes(test.url))
                      console.error("FAIL: the table lost part of the link")
                  if (!content.includes(test.order))
                      console.error("FAIL: the table lost part of the order number")
                  if (!content.includes(test.reference))
                      console.error("FAIL: the padded cell lost part of the reference")
                  if (!text.some(o => o.text === "Unsubscribe"))
                      console.error("FAIL: a short button label split beside a paragraph")
                  if (text.some(o => o.x + o.width > body.width + 1))
                      console.error("FAIL: table text exceeds the reader width")
                  if (web.fitScale !== 1) console.error("FAIL: a page with a long link is scaled to " + web.fitScale)
              } },
        ]
    }
}
