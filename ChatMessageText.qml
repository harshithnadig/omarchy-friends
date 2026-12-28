import QtQuick

TextEdit {
    id: body
    textFormat: TextEdit.PlainText
    readOnly: true
    selectByMouse: true
    wrapMode: TextEdit.Wrap

    Loader { id: webLinks }

    Component.onCompleted: {
        // Explicit document ranges and linkTo require Qt 6.11. Keep older Qt
        // versions selectable and plain without loading the link component.
        if (body.cursorSelection && typeof body.cursorSelection.linkTo === "function")
            webLinks.setSource("ChatMessageLinks.qml", { message: body })
    }
}
