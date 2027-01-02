import QtQuick
import QtTest
import ".."

Item {
    width: 400; height: 200
    property var rows: []
    TextEdit { id: pasteTarget; visible: false }
    Column {
        Repeater {
            id: messages
            model: ChatMessageModel { messages: rows }
            delegate: ChatMessageText {
                required property var messageRow
                readonly property var modelData: messageRow
                text: modelData.text
            }
        }
    }
    TestCase {
        name: "ChatSelection"
        when: windowShown
        function test_refresh_data() {
            return [{tag: "chat", trim: false}, {tag: "circle", trim: true}]
        }
        function test_refresh(data) {
            rows = [{id: 'a', text: 'first'}, {id: 'b', text: 'copy me'}]
            const editor = messages.itemAt(1)
            editor.forceActiveFocus()
            editor.select(0, 4)
            verify(editor.activeFocus && editor.selectedText === 'copy')
            const next = JSON.parse(JSON.stringify(rows))
            if (data.trim) next.shift()
            next.push({id: 'c', text: 'incoming'})
            rows = next
            wait(1)
            const current = messages.itemAt(data.trim ? 0 : 1)
            compare(current.selectedText, 'copy')
            verify(current.activeFocus)
            verify(current === editor)
            pasteTarget.clear()
            pasteTarget.insert(0, 'sentinel')
            pasteTarget.selectAll()
            pasteTarget.copy()
            pasteTarget.clear()
            keyClick(Qt.Key_C, Qt.ControlModifier)
            pasteTarget.paste()
            compare(pasteTarget.text, 'copy')
            compare(messages.itemAt(messages.count - 1).text, 'incoming')
            rows = [{id: 'c', text: 'incoming'}, {id: 'b', text: 'edited', attachments: [{name: 'photo'}]}]
            compare(messages.itemAt(1).text, 'edited')
            compare(messages.itemAt(1).modelData.attachments[0].name, 'photo')
            rows = [{id: 'different', text: 'copy me'}]
            verify(!messages.itemAt(0).selectedText)
        }
    }
}
