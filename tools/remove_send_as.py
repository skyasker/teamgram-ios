#!/usr/bin/env python3
"""Remove sendAsPeers related code from ChatPresentationInterfaceState.swift"""
import re

filepath = "submodules/ChatPresentationInterfaceState/Sources/ChatPresentationInterfaceState.swift"

with open(filepath, "r") as f:
    content = f.read()

# 1. Remove property declarations
content = re.sub(r'    public let showSendAsPeers: Bool\n', '', content)
content = re.sub(r'    public let sendAsPeers: \[SendAsPeer\]\?\n', '', content)
content = re.sub(r'    public let currentSendAsPeerId: PeerId\?\n', '', content)

# 2. Remove init body assignments
content = re.sub(r'        self\.showSendAsPeers = [^\n]+\n', '', content)
content = re.sub(r'        self\.sendAsPeers = [^\n]+\n', '', content)
content = re.sub(r'        self\.currentSendAsPeerId = [^\n]+\n', '', content)

# 3. Remove equality checks (3-line blocks)
content = re.sub(r'        if lhs\.showSendAsPeers != rhs\.showSendAsPeers \{\n            return false\n        \}\n', '', content)
content = re.sub(r'        if lhs\.sendAsPeers != rhs\.sendAsPeers \{\n            return false\n        \}\n', '', content)
content = re.sub(r'        if lhs\.currentSendAsPeerId != rhs\.currentSendAsPeerId \{\n            return false\n        \}\n', '', content)

# 4. Remove inline params in init/copy calls: showSendAsPeers: <expr>, 
# These appear inline in very long lines
# Remove ", showSendAsPeers: self.showSendAsPeers" or ", showSendAsPeers: showSendAsPeers"
content = re.sub(r', showSendAsPeers: [^,)]+', '', content)
content = re.sub(r', sendAsPeers: [^,)]+', '', content)
content = re.sub(r', currentSendAsPeerId: [^,)]+', '', content)

# 5. Remove the three updated* methods
content = re.sub(r'\n    \n    public func updatedShowSendAsPeers\([^)]+\) -> ChatPresentationInterfaceState \{[^\n]+\n    \}', '', content)
content = re.sub(r'\n    \n    public func updatedSendAsPeers\([^)]+\) -> ChatPresentationInterfaceState \{[^\n]+\n    \}', '', content)
content = re.sub(r'\n    \n    public func updatedCurrentSendAsPeerId\([^)]+\) -> ChatPresentationInterfaceState \{[^\n]+\n    \}', '', content)

# 6. Remove init params: ", showSendAsPeers: Bool" etc in function signature
content = re.sub(r', showSendAsPeers: Bool', '', content)
content = re.sub(r', sendAsPeers: \[SendAsPeer\]\?', '', content)
content = re.sub(r', currentSendAsPeerId: PeerId\?', '', content)

with open(filepath, "w") as f:
    f.write(content)

print("Done!")
