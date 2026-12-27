import ProjectDescription

let project = Project(
    name: "PushNotification",
    settings: .settings(
        base: .init()
        .swiftVersion("5.7")
    ),
    targets: [
        Target(
            name: "PushNotification",
            platform: .iOS,
            product: .framework,
            bundleId: "com.framework.moneymong.PushNotification",
            deploymentTarget: .iOS(targetVersion: "15.0", devices: .iphone),
            sources: ["Sources/**"],
            dependencies: [
                .target(name: "PushNotificationInterface")
            ]
        ),
        Target(
            name: "PushNotificationInterface",
            platform: .iOS,
            product: .framework,
            bundleId: "com.framework.moneymong.PushNotificationInterface",
            deploymentTarget: .iOS(targetVersion: "15.0", devices: .iphone),
            sources: ["Interface/**"],
            dependencies: [
              .project(target: "BaseDomain", path: .relativeToRoot("Projects/Domain/BaseDomain"))
            ]
        ),
        Target(
            name: "PushNotificationTests",
            platform: .iOS,
            product: .unitTests,
            bundleId: "com.framework.moneymong.PushNotificationTests",
            deploymentTarget: .iOS(targetVersion: "15.0", devices: .iphone),
            sources: ["Tests/**"],
            dependencies: [
                .target(name: "PushNotification"),
                .target(name: "PushNotificationTesting"),
                .project(target: "BaseDomainTesting", path: .relativeToRoot("Projects/Domain/BaseDomain")),
            ]
        ),
        Target(
            name: "PushNotificationTesting",
            platform: .iOS,
            product: .staticLibrary,
            bundleId: "com.framework.moneymong.PushNotificationTesting",
            deploymentTarget: .iOS(targetVersion: "15.0", devices: .iphone),
            sources: ["Testing/**"],
            dependencies: [
                .target(name: "PushNotificationInterface")
            ]
        )
    ]
)
