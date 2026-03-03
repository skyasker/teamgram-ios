#!/usr/bin/env python3
"""Remove the three sendAsPeers updated* methods from ChatPresentationInterfaceState.swift"""

filepath = "submodules/ChatPresentationInterfaceState/Sources/ChatPresentationInterfaceState.swift"

with open(filepath, "r") as f:
    lines = f.readlines()

# Find and remove lines belonging to three methods
methods_to_remove = [
    "_unused_updatedShowSendAsPeers",
    "_unused_updatedSendAsPeers", 
    "_unused_updatedCurrentSendAsPeerId",
]

result = []
i = 0
while i < len(lines):
    skip = False
    for method in methods_to_remove:
        if method in lines[i]:
            # Skip this line and the next 2 lines (return stmt + closing })
            # But first check if the closing } is on line i+2
            skip = True
            # Find the closing } 
            j = i + 1
            depth = 1
            while j < len(lines) and depth > 0:
                for ch in lines[j]:
                    if ch == '{':
                        depth += 1
                    elif ch == '}':
                        depth -= 1
                j += 1
            i = j  # skip to after the closing }
            break
    if not skip:
        result.append(lines[i])
        i += 1

with open(filepath, "w") as f:
    f.writelines(result)

print(f"Done! Removed {len(lines) - len(result)} lines")
