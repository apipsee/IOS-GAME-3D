import Foundation
import RealityKit

/// Drop a same-named USDZ into Assets/USDZ and include it in the Xcode target.
/// Missing files automatically fall back to code-generated primitive models.
enum ModelCatalog {
    static func loadOrProcedural(_ resourceName: String, fallback: () -> Entity) -> Entity {
        if let url = Bundle.main.url(forResource: resourceName, withExtension: "usdz"),
           let entity = try? Entity.load(contentsOf: url) {
            entity.name = resourceName
            return entity
        }
        return fallback()
    }
}
