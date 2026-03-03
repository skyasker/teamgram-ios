#!/usr/bin/env python3
"""Remove silentPost / sendAsPeer / sendAsPeers code from ChatTextInputPanelNode.swift"""

import re

path = "submodules/TelegramUI/Sources/ChatTextInputPanelNode.swift"

with open(path, "r") as f:
    src = f.read()

original = src

# ── 1. "case .input, .silentPost:" → "case .input:"
src = src.replace(
    "        case .input, .silentPost:\n",
    "        case .input:\n",
    1
)

# ── 2. Remove silentPost case in imageAndInsets switch
src = src.replace(
    """            case let .silentPost(value):
                if value {
                    return (PresentationResourcesChat.chatInputTextFieldSilentPostOnImage(theme), nil, strings.VoiceOver_SilentPostOn, 1.0, UIEdgeInsets())
                } else {
                    return (PresentationResourcesChat.chatInputTextFieldSilentPostOffImage(theme), nil, strings.VoiceOver_SilentPostOff, 1.0, UIEdgeInsets())
                }
""",
    "",
)

# ── 3. "case .input, .silentPost, .scheduledMessages, .gift:"
src = src.replace(
    "        case .input, .silentPost, .scheduledMessages, .gift:",
    "        case .input, .scheduledMessages, .gift:",
)

# ── 4. Remove silentPost animation block in updateLayout, replacing with the else branch content
old_silent_block = """                if case let .silentPost(muted) = item {
                    if case let .silentPost(previousMuted) = previousItem {
                        if muted {
                            animationName = "input_anim_channelMute"
                        } else {
                            animationName = "input_anim_channelUnmute"
                        }
                        if muted != previousMuted {
                            animationMode = .animating(loop: false)
                        }
                    } else {
                        animationName = "input_anim_channelMute"
                    }
                } else {
                    var previousInputMode: ChatTextInputAccessoryItem.InputMode?"""

new_silent_block = """                    var previousInputMode: ChatTextInputAccessoryItem.InputMode?"""

src = src.replace(old_silent_block, new_silent_block, 1)

# The matching closing brace of the `else {` that we eliminated: we need to remove one extra `}` indented at 16 spaces
# It appears right before animationView.update call. Let's search for it precisely.
# The structure is:  } (closes inner switch)}  then animationView.update
# We'll look for the pattern that closes the removed else block
old_close = """                    }
                }
                animationView.update("""
new_close = """                    }
                animationView.update("""
src = src.replace(old_close, new_close, 1)

# ── 5. Remove sendAsAvatar property declarations (4 lines)
src = src.replace(
    """    let sendAsAvatarButtonNode: HighlightableButtonNode
    let sendAsAvatarReferenceNode: ContextReferenceContentNode
    let sendAsAvatarContainerNode: ContextControllerSourceNode
    private let sendAsAvatarNode: AvatarNode
    
    let attachmentButton""",
    """    let attachmentButton""",
    1
)

# ── 6. Remove sendAs node init lines (5 lines)
src = src.replace(
    """        self.sendAsAvatarButtonNode = HighlightableButtonNode()
        self.sendAsAvatarReferenceNode = ContextReferenceContentNode()
        self.sendAsAvatarContainerNode = ContextControllerSourceNode()
        self.sendAsAvatarContainerNode.animateScale = false
        self.sendAsAvatarNode = AvatarNode(font: avatarPlaceholderFont(size: 16.0))
        
        self.attachmentButton""",
    """        self.attachmentButton""",
    1
)

# ── 7. Remove sendAsAvatarContainerNode.activated block + tap + highlight blocks
src = src.replace(
    """        self.sendAsAvatarContainerNode.activated = { [weak self] gesture, _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.interfaceInteraction?.openSendAsPeer(strongSelf.sendAsAvatarReferenceNode, gesture)
        }
        
        self.sendAsAvatarButtonNode.addTarget(self, action: #selector(self.sendAsAvatarButtonPressed), forControlEvents: .touchUpInside)
        self.sendAsAvatarButtonNode.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    let transition: ContainedViewLayoutTransition = .animated(duration: 0.3, curve: .spring)
                    transition.updateTransformScale(node: strongSelf.sendAsAvatarButtonNode, scale: 0.85)
                } else {
                    let transition: ContainedViewLayoutTransition = .animated(duration: 0.5, curve: .spring)
                    transition.updateTransformScale(node: strongSelf.sendAsAvatarButtonNode, scale: 1.0)
                }
            }
        }
        
        self.menuButton.addTarget""",
    """        self.menuButton.addTarget""",
    1
)

# ── 8. Remove sendAsAvatar addSubnode calls
src = src.replace(
    """        self.sendAsAvatarContainerNode.addSubnode(self.sendAsAvatarReferenceNode)
        self.sendAsAvatarReferenceNode.addSubnode(self.sendAsAvatarNode)
        self.sendAsAvatarButtonNode.addSubnode(self.sendAsAvatarContainerNode)
        self.clippingNode.addSubnode(self.sendAsAvatarButtonNode)
        
        self.clippingNode.addSubnode(self.menuButton)""",
    """        self.clippingNode.addSubnode(self.menuButton)""",
    1
)

# ── 9. Remove sendAsPeers layout block in updateSendButtonEnabled(interfaceState:)
# Lines ~1402-1422: isSendAsButton setup + sendAsAvatarNode config
src = src.replace(
    """        var hasMenuButton = false
        var menuButtonExpanded = false
        var isSendAsButton = false
        
        let mediaRecordingState = interfaceState.inputTextPanelState.mediaRecordingState
        if let sendAsPeers = interfaceState.sendAsPeers, !sendAsPeers.isEmpty && interfaceState.editMessageState == nil {
            hasMenuButton = true
            menuButtonExpanded = false
            isSendAsButton = true
            self.sendAsAvatarNode.isHidden = false
            
            var currentPeer = sendAsPeers.first(where: { $0.peer.id == interfaceState.currentSendAsPeerId})?.peer
            if currentPeer == nil {
                currentPeer = sendAsPeers.first?.peer
            }
            if let context = self.context, let peer = currentPeer {
                self.sendAsAvatarNode.setPeer(context: context, theme: interfaceState.theme, peer: EnginePeer(peer), emptyColor: interfaceState.theme.list.mediaPlaceholderColor)
            }
        } else {
            self.sendAsAvatarNode.isHidden = true
        }""",
    """        var hasMenuButton = false
        var menuButtonExpanded = false
        let isSendAsButton = false
        
        let mediaRecordingState = interfaceState.inputTextPanelState.mediaRecordingState""",
    1
)

# ── 10. Remove sendAsPeers.isEmpty branch inside `if self.presentationInterfaceState != interfaceState`
src = src.replace(
    """            if let sendAsPeers = interfaceState.sendAsPeers, !sendAsPeers.isEmpty {
                self.menuButtonIconNode.enqueueState(.close, animated: false)
            }
            
            let buttonTitle""",
    """            let buttonTitle""",
    1
)

# ── 11. Remove silentPosting condition from placeholder update trigger (strip the one OR clause)
src = src.replace(
    "            if peerUpdated || previousState?.interfaceState.silentPosting != interfaceState.interfaceState.silentPosting || themeUpdated",
    "            if peerUpdated || themeUpdated",
    1
)

# ── 12. Remove sendAs frame update lines (4 lines)
src = src.replace(
    """        transition.updateFrame(node: self.sendAsAvatarButtonNode, frame: menuButtonFrame)
        transition.updateFrame(node: self.sendAsAvatarContainerNode, frame: CGRect(origin: CGPoint(), size: menuButtonFrame.size))
        transition.updateFrame(node: self.sendAsAvatarReferenceNode, frame: CGRect(origin: CGPoint(), size: menuButtonFrame.size))
        transition.updateFrame(node: self.sendAsAvatarNode, frame: CGRect(origin: CGPoint(), size: menuButtonFrame.size))
        
        let showMenuButton""",
    """        let showMenuButton""",
    1
)

# ── 13. Replace isSendAsButton visibility block with simple (non-sendAs) logic
src = src.replace(
    """        let showMenuButton = hasMenuButton && interfaceState.interfaceState.mediaDraftState == nil
        if isSendAsButton {
            if interfaceState.showSendAsPeers {
                transition.updateTransformScale(node: self.menuButton, scale: 1.0)
                transition.updateAlpha(node: self.menuButton, alpha: 1.0)
                
                transition.updateTransformScale(node: self.sendAsAvatarButtonNode, scale: 0.001)
                transition.updateAlpha(node: self.sendAsAvatarButtonNode, alpha: 0.0)
            } else {
                transition.updateTransformScale(node: self.menuButton, scale: 0.001)
                transition.updateAlpha(node: self.menuButton, alpha: 0.0)
                
                transition.updateTransformScale(node: self.sendAsAvatarButtonNode, scale: showMenuButton ? 1.0 : 0.001)
                transition.updateAlpha(node: self.sendAsAvatarButtonNode, alpha: showMenuButton ? 1.0 : 0.0)
            }
        } else {
            transition.updateTransformScale(node: self.menuButton, scale: showMenuButton ? 1.0 : 0.001)
            transition.updateAlpha(node: self.menuButton, alpha: showMenuButton ? 1.0 : 0.0)
            
            transition.updateTransformScale(node: self.sendAsAvatarButtonNode, scale: 0.001)
            transition.updateAlpha(node: self.sendAsAvatarButtonNode, alpha: 0.0)
        }
        self.menuButton.isUserInteractionEnabled = hasMenuButton
        self.sendAsAvatarButtonNode.isUserInteractionEnabled = hasMenuButton && isSendAsButton""",
    """        let showMenuButton = hasMenuButton && interfaceState.interfaceState.mediaDraftState == nil
        transition.updateTransformScale(node: self.menuButton, scale: showMenuButton ? 1.0 : 0.001)
        transition.updateAlpha(node: self.menuButton, alpha: showMenuButton ? 1.0 : 0.0)
        self.menuButton.isUserInteractionEnabled = hasMenuButton""",
    1
)

# ── 14. Remove sendAsAvatarButtonPressed @objc function
src = src.replace(
    """    @objc func sendAsAvatarButtonPressed() {
        self.interfaceInteraction?.openSendAsPeer(self.sendAsAvatarReferenceNode, nil)
    }
    
    @objc func menuButtonPressed""",
    """    @objc func menuButtonPressed""",
    1
)

# ── 15. Remove sendAsPeers check in menuButtonPressed body
src = src.replace(
    """        if let sendAsPeers = presentationInterfaceState.sendAsPeers, !sendAsPeers.isEmpty {
            self.interfaceInteraction?.updateShowSendAsPeers { value in
                return !value
            }
        }
    }

    @objc func attachmentButtonPressed""",
    """    }

    @objc func attachmentButtonPressed""",
    1
)

# ── 16. Remove `.silentPost:` case in accessory button tap handler
src = src.replace(
    """                case .silentPost:
                    self.interfaceInteraction?.toggleSilentPost()
""",
    "",
    1
)

if src == original:
    print("WARNING: No changes made!")
else:
    with open(path, "w") as f:
        f.write(src)
    print("Done! Changes applied.")

# Verify
import subprocess
result = subprocess.run(
    ["grep", "-c", r"silentPost\|sendAsAvatar\|sendAsPeers\b\|openSendAsPeer\|showSendAsPeers"],
    capture_output=True, text=True,
    cwd="/Users/xsun/x/apple/teamgram-ios",
    input=src
)
print(f"Remaining hits: {result.stdout.strip()}")
