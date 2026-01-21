import Foundation
import UIKit
import Display
import CoreLocation
import Photos
import Postbox
import TelegramCore
import AccountContext
import MediaEditor
import DrawingUI

extension MediaEditorScreenImpl {
    func isEligibleForDraft() -> Bool {
        guard let mediaEditor = self.node.mediaEditor else {
            return false
        }
        let entities = self.node.entitiesView.entities.filter { !($0 is DrawingMediaEntity) }
        let codableEntities = DrawingEntitiesView.encodeEntities(entities, entitiesView: self.node.entitiesView)
        mediaEditor.setDrawingAndEntities(data: nil, image: mediaEditor.values.drawing, entities: codableEntities)
        
        if case .avatarEditor = self.mode {
            return false
        }
        
        let filteredEntities = self.node.entitiesView.entities.filter { entity in
            if entity is DrawingMediaEntity {
                return false
            } else if let entity = entity as? DrawingStickerEntity {
                switch entity.content {
                case .message, .gift:
                    return false
                default:
                    break
                }
            }
            return true
        }
        
        let values = mediaEditor.values
        let filteredValues = values.withUpdatedEntities([])
        
        let caption = self.getCaption()
        if let subject = self.node.subject {
            if case .asset = subject, !values.hasChanges && caption.string.isEmpty {
                return false
            } else if case .message = subject, !filteredValues.hasChanges && filteredEntities.isEmpty && caption.string.isEmpty {
                return false
            } else if case .gift = subject, !filteredValues.hasChanges && filteredEntities.isEmpty && caption.string.isEmpty {
                return false
            } else if case .empty = subject, !self.node.hasAnyChanges && !self.node.drawingView.internalState.canUndo {
                return false
            } else if case .videoCollage = subject {
                return false
            }
        }
        return true
    }
    
    func saveDraft(id: Int64?, edit: Bool = false) {
        return
    }
}
