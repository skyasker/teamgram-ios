#!/usr/bin/env python3
"""Remove sendAsPeers and silentPostTooltip from ChatController.swift"""
import re

filepath = "submodules/TelegramUI/Sources/ChatController.swift"

with open(filepath, "r") as f:
    content = f.read()

# 1. Remove var sendAsPeersDisposable declaration
content = content.replace("    var sendAsPeersDisposable: Disposable?\n", "")

# 2. Remove weak var silentPostTooltipController declaration  
content = content.replace("    weak var silentPostTooltipController: TooltipController?\n", "")

# 3. Remove sendAsPeersDisposable?.dispose() call
content = content.replace("            self.sendAsPeersDisposable?.dispose()\n", "")

# 4. Remove silentPostTooltipController?.dismiss() calls
content = content.replace("        self.silentPostTooltipController?.dismiss()\n", "")

# 5. Remove the sendAsPeerId block when sending messages
send_as_block = (
    '                if let sendAsPeerId = self.presentationInterfaceState.currentSendAsPeerId {\n'
    '                    if attributes.first(where: { $0 is SendAsMessageAttribute }) == nil {\n'
    '                        attributes.append(SendAsMessageAttribute(peerId: sendAsPeerId))\n'
    '                    }\n'
    '                }\n'
)
content = content.replace(send_as_block, "")

# 6. Remove currentSendAsPeerId == nil from activity conditions
content = content.replace(
    " && strongSelf.presentationInterfaceState.currentSendAsPeerId == nil",
    ""
)

# 7. Remove .updatedCurrentSendAsPeerId(...) calls in update blocks
content = re.sub(r'             \.updatedCurrentSendAsPeerId\([^)]+\)\n', '', content)
content = re.sub(r'\.updatedCurrentSendAsPeerId\([^)]+\)', '', content)

# 8. Remove the local var currentSendAsPeerId and assignment blocks
# Pattern 1 (at lines ~4049-4064):
pattern1 = (
    "                        var currentSendAsPeerId: PeerId?\n"
    "                        var autoremoveTimeout: Int32?"
)
replacement1 = "                        var autoremoveTimeout: Int32?"
content = content.replace(pattern1, replacement1)

# Pattern for: currentSendAsPeerId = cachedChannelData.sendAsPeerId
content = re.sub(r'                            currentSendAsPeerId = cachedChannelData\.sendAsPeerId\n', '', content)
content = re.sub(r'                currentSendAsPeerId = cachedData\.sendAsPeerId\n', '', content)

# Pattern 2 (at lines ~4454-4456): var currentSendAsPeerId block
pattern2 = (
    "                            var currentSendAsPeerId: PeerId?\n"
    "                            if let peer = peerView.peers[peerView.peerId] as? TelegramChannel, let cachedData = peerView.cachedData as? CachedChannelData {\n"
    "                                currentSendAsPeerId = cachedData.sendAsPeerId\n"
    "                                if case .group = peer.info {\n"
    "                                    peerGeoLocation = cachedData.peerGeoLocation\n"
    "                                }\n"
    "                            }\n"
)
replacement2 = (
    "                            if let peer = peerView.peers[peerView.peerId] as? TelegramChannel, let cachedData = peerView.cachedData as? CachedChannelData {\n"
    "                                if case .group = peer.info {\n"
    "                                    peerGeoLocation = cachedData.peerGeoLocation\n"
    "                                }\n"
    "                            }\n"
)
content = content.replace(pattern2, replacement2)

with open(filepath, "w") as f:
    f.write(content)

print("Done!")
