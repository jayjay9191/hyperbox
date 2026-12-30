import QtQuick
import QtTest
import Hyperbox
import Hyperbox.Ui

Item {
    id: test
    width: 1280
    height: 800
    property bool busy: true
    readonly property string out: Qt.application.arguments.filter(a => !a.startsWith("-qmljsdebugger="))[2]
    readonly property var actions: shell.readerActions
    property real first: -1
    property real second: -1
    property int phase: 0
    property int ticks: 0
    property bool captured: false
    AppShell { id: shell; anchors.fill: parent }
    TestEvent { id: input }
    function fail(msg) { console.error("FAIL", phase, msg); Qt.exit(2) }
    function entry(id) {
        for (let i = 0; i < actions.menu.count; i++)
            if (actions.menu.itemAt(i)?.entry?.id === id) return true
        return false
    }
    function next() { console.log("done", phase); phase++; ticks = 0 }
    Timer {
        running: true
        repeat: true
        interval: 100
        onTriggered: {
            if (++ticks > 120) { fail("timeout"); return }
            switch (phase) {
            case 0:
                if (!shell.thread || shell.currentThread < 0 || actions.current?.id !== shell.currentThread || !(actions.current.spamId >= 0)) return
                first = shell.currentThread
                actions.runOpen(first, "spam")
                next()
                break
            case 1:
                if (shell.threads.rowOf(first) >= 0 || !shell.thread || shell.currentThread < 0 || first === shell.currentThread || actions.current?.id !== shell.currentThread || !(actions.current.spamId >= 0)) return
                second = shell.currentThread
                actions.runOpen(second, "spam")
                next()
                break
            case 2:
                if (shell.threads.rowOf(second) >= 0 || ticks < 6) return
                shell.go(-1, "spam", "")
                next()
                break
            case 3:
                if (shell.threads.rowOf(first) < 0 || shell.threads.rowOf(second) < 0 || ticks < 9) return
                actions.showThread(shell.currentThread, shell, 420, 100, false)
                next()
                break
            case 4:
                if (!actions.menu.visible || ticks < 5) return
                if (!actions.targets[0]?.inSpam || actions.targets[0]?.inTrash || !entry("notSpam") || !entry("delete")) { fail("missing action"); return }
                test.Window.window.contentItem.grabToImage(result => { captured = result.saveToFile(test.out) })
                next()
                break
            case 5:
                if (!captured) return
                actions.dismiss()
                shell.threads.toggleChecked(shell.threads.rowOf(first))
                shell.threads.toggleChecked(shell.threads.rowOf(second))
                next()
                break
            case 6:
                if (actions.selected.length !== 2 || ticks < 5) return
                actions.showThread(first, shell, 420, 100, false)
                next()
                break
            case 7:
                if (!actions.menu.visible || ticks < 4) return
                if (!entry("delete") || !entry("clear")) { fail("no bulk delete"); return }
                actions.dismiss()
                next()
                break
            case 8:
                if (ticks < 6) return
                input.keyClick(Qt.Key_Delete, Qt.NoModifier, -1)
                next()
                break
            case 9:
                if (shell.threads.rowOf(first) >= 0 || shell.threads.rowOf(second) >= 0 || shell.toast.message !== "Moved 2 threads to Trash") return
                shell.toast.actionClicked()
                next()
                break
            case 10:
                if (shell.threads.rowOf(first) < 0 || shell.threads.rowOf(second) < 0) return
                console.log("Spam menu, selection, Delete and Undo passed")
                test.busy = false
                Qt.exit(0)
            }
        }
    }
}
