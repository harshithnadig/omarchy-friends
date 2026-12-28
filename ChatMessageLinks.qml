import QtQuick

TextSelection {
    id: span
    required property TextEdit message
    document: message.textDocument

    // Annotate the existing plain document without disturbing the user's selection.
    function markWebsites() {
        const source = message.text
        const tokens = /\S+/g
        // Match whole tokens, not a domain inside an email, another scheme or userinfo.
        const website = /^(https?:\/\/)?(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}(?::(\d{1,5}))?(?:[/?#][^<>"\\\s]*)?$/i
        let match
        let count = 0
        while (count < 32 && (match = tokens.exec(source))) {
            const token = match[0]
            if (token.length > 2048 || /[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060-\u206f]/.test(token)) continue
            const leading = token.match(/^[([{"'“‘<]*/)[0].length
            let label = token.slice(leading).replace(/[.,;:!?\]}"'”’>]+$/, "")
            // Drop surrounding punctuation but keep e.g. a Wikipedia path ending in (film).
            let extra = (label.match(/\)/g) || []).length - (label.match(/\(/g) || []).length
            while (extra-- > 0 && label.endsWith(")")) label = label.slice(0, -1)
            const parts = website.exec(label)
            if (!parts || (parts[2] && (+parts[2] === 0 || +parts[2] > 65535))) continue
            const scheme = parts[1] || ""
            const target = (scheme.toLowerCase() || "https://") + label.slice(scheme.length)
            span.selectionStart = match.index + leading
            span.selectionEnd = match.index + leading + label.length
            span.linkTo(target)
            span.font.underline = true
            span.color = message.color
            count++
        }
    }

    Component.onCompleted: markWebsites()

    property Connections messageChanges: Connections {
        target: span.message
        function onTextChanged() { Qt.callLater(span.markWebsites) }
        function onColorChanged() { Qt.callLater(span.markWebsites) }
    }
}
