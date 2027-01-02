import QtQuick

// Replacing a Repeater array destroys even unchanged editors mid-selection.
ListModel {
    id: root
    required property var messages

    function keyFor(row) {
        return row.id ? String(row.id) : JSON.stringify([row.timestamp, row.public_key, row.from_name, row.text || row.message])
    }

    function sync() {
        const keys = messages.map(keyFor)
        const remaining = new Set(keys)
        for (let i = count - 1; i >= 0; --i) {
            if (!remaining.has(get(i).rowKey)) remove(i)
        }
        for (let i = 0; i < messages.length; ++i) {
            const key = keys[i]
            let at = i
            while (at < count && get(at).rowKey !== key) ++at
            if (at === count) {
                insert(i, {rowKey: key, messageRow: messages[i]})
            } else {
                if (at !== i) move(at, i, 1)
                set(i, {messageRow: messages[i]})
            }
        }
        if (count > messages.length) remove(messages.length, count - messages.length)
    }

    onMessagesChanged: sync()
}
