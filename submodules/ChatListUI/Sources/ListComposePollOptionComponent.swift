import Foundation
import UIKit
import ComponentFlow
import AccountContext
import TelegramPresentationData
import TextFieldComponent

public final class ListComposePollOptionComponent: Component {
    public enum InputMode: Equatable {
        case keyboard
        case emoji
    }
    
    public struct ResetText: Equatable {
        public let value: NSAttributedString
        
        public init(value: NSAttributedString) {
            self.value = value
        }
    }
    
    public let externalState: TextFieldComponent.ExternalState
    public let context: AccountContext
    public let theme: PresentationTheme
    public let strings: PresentationStrings
    public let placeholder: NSAttributedString
    public let resetText: ResetText?
    public let characterLimit: Int
    public let enableInlineAnimations: Bool
    public let emptyLineHandling: TextFieldComponent.EmptyLineHandling
    public let returnKeyAction: (() -> Void)?
    public let backspaceKeyAction: (() -> Void)?
    public let selection: TextFieldComponent.InputState?
    public let inputMode: InputMode?
    public let alwaysDisplayInputModeSelector: Bool
    public let toggleInputMode: () -> Void
    
    public init(
        externalState: TextFieldComponent.ExternalState,
        context: AccountContext,
        theme: PresentationTheme,
        strings: PresentationStrings,
        placeholder: NSAttributedString,
        resetText: ResetText?,
        characterLimit: Int,
        enableInlineAnimations: Bool,
        emptyLineHandling: TextFieldComponent.EmptyLineHandling,
        returnKeyAction: (() -> Void)?,
        backspaceKeyAction: (() -> Void)?,
        selection: TextFieldComponent.InputState?,
        inputMode: InputMode?,
        alwaysDisplayInputModeSelector: Bool,
        toggleInputMode: @escaping () -> Void
    ) {
        self.externalState = externalState
        self.context = context
        self.theme = theme
        self.strings = strings
        self.placeholder = placeholder
        self.resetText = resetText
        self.characterLimit = characterLimit
        self.enableInlineAnimations = enableInlineAnimations
        self.emptyLineHandling = emptyLineHandling
        self.returnKeyAction = returnKeyAction
        self.backspaceKeyAction = backspaceKeyAction
        self.selection = selection
        self.inputMode = inputMode
        self.alwaysDisplayInputModeSelector = alwaysDisplayInputModeSelector
        self.toggleInputMode = toggleInputMode
    }
    
    public static func ==(lhs: ListComposePollOptionComponent, rhs: ListComposePollOptionComponent) -> Bool {
        if lhs.externalState !== rhs.externalState {
            return false
        }
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if !lhs.placeholder.isEqual(rhs.placeholder) {
            return false
        }
        if lhs.resetText != rhs.resetText {
            return false
        }
        if lhs.characterLimit != rhs.characterLimit {
            return false
        }
        if lhs.enableInlineAnimations != rhs.enableInlineAnimations {
            return false
        }
        if lhs.emptyLineHandling != rhs.emptyLineHandling {
            return false
        }
        if lhs.inputMode != rhs.inputMode {
            return false
        }
        return true
    }
    
    public final class View: UIView {
        private let textField = ComponentView<Empty>()
        private var component: ListComposePollOptionComponent?
        private weak var state: EmptyComponentState?
        
        var currentAttributedText: NSAttributedString {
            if let textFieldView = self.textField.view as? TextFieldComponent.View {
                return textFieldView.getAttributedText()
            }
            return NSAttributedString()
        }
        
        func activateInput() {
            (self.textField.view as? TextFieldComponent.View)?.activateInput()
        }
        
        func insertText(text: NSAttributedString) {
            (self.textField.view as? TextFieldComponent.View)?.insertText(text)
        }
        
        func backwardsDeleteText() {
            (self.textField.view as? TextFieldComponent.View)?.deleteBackward()
        }
        
        func update(component: ListComposePollOptionComponent, availableSize: CGSize, state: EmptyComponentState, transition: ComponentTransition) -> CGSize {
            self.component = component
            self.state = state
            
            let textFieldSize = self.textField.update(
                transition: transition,
                component: AnyComponent(TextFieldComponent(
                    context: component.context,
                    theme: component.theme,
                    strings: component.strings,
                    externalState: component.externalState,
                    fontSize: 17.0,
                    textColor: component.theme.list.itemPrimaryTextColor,
                    accentColor: component.theme.list.itemAccentColor,
                    insets: UIEdgeInsets(top: 8.0, left: 0.0, bottom: 8.0, right: 0.0),
                    hideKeyboard: false,
                    customInputView: nil,
                    placeholder: component.placeholder,
                    resetText: component.resetText?.value,
                    assumeIsEditing: false,
                    isOneLineWhenUnfocused: true,
                    characterLimit: component.characterLimit,
                    enableInlineAnimations: component.enableInlineAnimations,
                    emptyLineHandling: component.emptyLineHandling,
                    formatMenuAvailability: .none,
                    lockedFormatAction: {},
                    present: { _ in },
                    paste: { _ in },
                    returnKeyAction: component.returnKeyAction,
                    backspaceKeyAction: component.backspaceKeyAction
                )),
                environment: {},
                containerSize: availableSize
            )
            
            if let textFieldView = self.textField.view {
                if textFieldView.superview == nil {
                    self.addSubview(textFieldView)
                }
                textFieldView.frame = CGRect(origin: .zero, size: textFieldSize)
            }
            
            return textFieldSize
        }
    }
    
    public func makeView() -> View {
        return View()
    }
    
    public func update(view: View, availableSize: CGSize, state: EmptyComponentState, environment: Environment<Empty>, transition: ComponentTransition) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, transition: transition)
    }
}
