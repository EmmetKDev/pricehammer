// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ReForge",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ReForge", targets: ["ReForge"])
    ],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift", from: "2.0.0")
    ],
    targets: [
        .target(
            name: "ReForge",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift")
            ],
            path: "Sources/ReForge"
        )
    ]
)
