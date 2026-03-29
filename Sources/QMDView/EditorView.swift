import SwiftUI

struct EditorView: NSViewRepresentable {
    @Binding var text: String
    @Binding var fontSize: CGFloat
    
    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        let textView = scrollView.documentView as! NSTextView
        
        textView.isRichText = false
        textView.font = .monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.autoresizingMask = [.width, .height]
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.delegate = context.coordinator
        textView.string = text
        
        // Enable line numbers
        scrollView.hasVerticalRuler = true
        scrollView.verticalRulerView = LineNumberRulerView(textView: textView)
        
        return scrollView
    }
    
    func updateNSView(_ nsView: NSScrollView, context: Context) {
        let textView = nsView.documentView as! NSTextView
        
        // Update font size
        textView.font = .monospacedSystemFont(ofSize: fontSize, weight: .regular)
        
        // Only update text if it's different (to avoid cursor jumping)
        if textView.string != text {
            let selectedRange = textView.selectedRange
            textView.string = text
            textView.selectedRange = selectedRange
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, NSTextViewDelegate {
        var parent: EditorView
        
        init(_ parent: EditorView) {
            self.parent = parent
        }
        
        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.text = textView.string
        }
    }
}

// Simple line number ruler view
class LineNumberRulerView: NSRulerView {
    weak var textView: NSTextView?
    
    init(textView: NSTextView) {
        self.textView = textView
        super.init(scrollView: textView.enclosingScrollView, orientation: .verticalRuler)
        self.clientView = textView
        self.ruleThickness = 40
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard let textView = textView,
              let layoutManager = textView.layoutManager else { return }
        
        let textContainer = textView.textContainer!
        let contentRect = layoutManager.usedRect(for: textContainer)
        
        NSColor.controlBackgroundColor.setFill()
        rect.fill()
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .right
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 10, weight: .regular),
            .foregroundColor: NSColor.secondaryLabelColor,
            .paragraphStyle: paragraphStyle
        ]
        
        // Get visible range
        let visibleRect = textView.visibleRect
        let glyphRange = layoutManager.glyphRange(forBoundingRect: visibleRect, in: textContainer)
        let charRange = layoutManager.characterRange(forGlyphRange: glyphRange, actualGlyphRange: nil)
        
        let string = textView.string as NSString
        let startLine = string.substring(with: NSRange(location: 0, length: charRange.location))
            .components(separatedBy: .newlines).count
        
        var lineNumber = startLine
        var currentY: CGFloat = 0
        
        layoutManager.enumerateLineFragments(forGlyphRange: glyphRange) { _, usedRect, _, _, stop in
            let lineRect = NSRect(x: 0, y: usedRect.origin.y, width: self.ruleThickness - 8, height: usedRect.height)
            let lineString = "\(lineNumber)" as NSString
            lineString.draw(in: lineRect, withAttributes: attributes)
            lineNumber += 1
            currentY = usedRect.maxY
        }
    }
}
