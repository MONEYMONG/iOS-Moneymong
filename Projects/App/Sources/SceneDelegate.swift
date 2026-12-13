import UIKit

import Auth
import AuthInterface
import Agency
import AgencyInterface
import AgencyFeature
import AgencyFeatureInterface
import BaseDomain
import BaseFeature
import DesignSystem
import Ledger
import LedgerInterface
import LedgerFeature
import LedgerFeatureInterface
import MyPageFeature
import MyPageFeatureInterface
import MMNetwork
import MMStorage
import PushNotification
import PushNotificationInterface
import Repository
import SignFeature
import User
import UserInterface
import Utility

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  let localStorage = LocalStorage()
  private var appCoordinator: AppCoordinator?
  private var deepLinkRouter: DeepLinkRouter?
  private let deepLinkParser = DeepLinkParser()
  var window: UIWindow?
  
  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    Fonts.registerFont()
    registerDependency(localStorage: localStorage)

    let navigationController = UINavigationController()
    
    guard let windowScene = (scene as? UIWindowScene) else { return }
    window = UIWindow(windowScene: windowScene)
    self.window?.makeKeyAndVisible()
    self.window?.rootViewController = navigationController
    
    self.appCoordinator = AppCoordinator(
      navigationController: navigationController,
      deepLinkRouter: deepLinkRouter
    )
    appCoordinator?.start(animated: false)
    
    self.scene(scene, openURLContexts: connectionOptions.urlContexts)
    
    if let userActivity = connectionOptions.userActivities.first(
      where: { $0.activityType == NSUserActivityTypeBrowsingWeb }
    ) {
      self.scene(scene, continue: userActivity)
    }
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    guard let url = URLContexts.first?.url else { return }

    if let deepLink = deepLinkParser.parse(url: url, selectedAgencyID: localStorage.selectedAgency) {
      deepLinkRouter?.handle(deepLink)
    } else {
      KakaoAuthManager.shared.openURL(url)
    }
  }
  
  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    guard let deepLink = deepLinkParser.parse(userActivity: userActivity) else { return }
    deepLinkRouter?.handle(deepLink)
  }

  func sceneDidDisconnect(_ scene: UIScene) {}
  
  func sceneDidBecomeActive(_ scene: UIScene) {}
  
  func sceneWillResignActive(_ scene: UIScene) {}
  
  func sceneWillEnterForeground(_ scene: UIScene) {}
  
  func sceneDidEnterBackground(_ scene: UIScene) {}
}

extension SceneDelegate {
  func registerDependency(localStorage: LocalStorage) {
    let networkManager = NetworkManager()
    let contentFormatter = ContentFormatter()
    let memoryCache = MemoryCache()
    let widgetRefreshController = WidgetRefreshController()
    
    networkManager.tokenIntercepter = TokenRequestIntercepter(
      localStorage: localStorage,
      tokenRepository: TokenRepository(
        networkManager: networkManager,
        localStorage: localStorage
      )
    )
    
    // MARK: Common Object
    DIContainer.shared.register(type: LedgerServiceInterface.self) {
      return LedgerService()
    }
    
    DIContainer.shared.register(type: ContentFormatter.self) {
      return ContentFormatter()
    }

    // MARK: - DeepLink
    let deepLinkRouter = DeepLinkRouter(
      confirmCertificateCodeUseCase: ConfirmCertificateCodeUseCase(
        agencyRepo: AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache),
        userRepo: UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      ),
      getMyAgencyUseCase: GetMyAgencyUseCase(
        repo: AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      ),
      updateSelectedAgencyUseCase: UpdateSelectedAgencyUseCase(
        userRepo: UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      ),
      ledgerService: DIContainer.shared.resolve(type: LedgerServiceInterface.self)
    )
    self.deepLinkRouter = deepLinkRouter
    DIContainer.shared.register(type: DeepLinkRouterInterface.self) {
      return deepLinkRouter
    }

    // MARK: - Push Notification Tap
    // 알림 탭도 위젯·초대 링크와 같은 DeepLink로 바꿔 라우터에 넘긴다.
    // 메인 화면이 준비되기 전(앱이 꺼져 있던 경우, 로그인 전)이면 라우터가 보관했다가 메인 진입 시 처리한다.
    let deepLinkParser = self.deepLinkParser
    PushNotificationManager.shared.onNotificationTap = { [weak deepLinkRouter] userInfo in
      guard let deepLink = deepLinkParser.parse(userInfo: userInfo) else { return }
      deepLinkRouter?.handle(deepLink)
    }
    
    
    // MARK: - Push Token Refresh
    // 로그인·자동 로그인 시 등록은 Auth UseCase가 처리한다.
    // 로그인 상태에서 FCM 토큰이 새로 발급·갱신될 때(예: 로그인 후 알림 권한 허용)는 여기서 서버에 등록한다.
    let notificationRepo = NotificationRepository(networkManager: networkManager, localStorage: localStorage)
    PushNotificationManager.shared.onTokenRefresh = { [localStorage] _ in
      guard localStorage.accessToken != nil else { return }
      Task { try? await notificationRepo.registerDeviceToken() }
    }

    // MARK: - User UseCase Dependency
    DIContainer.shared.register(type: GetMyInfoUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetMyInfoUseCase(userRepo: userRepo)
    }
    
    DIContainer.shared.register(type: GetSelectedAgencyUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetSelectedAgencyUseCase(userRepo: userRepo)
    }
    
    DIContainer.shared.register(type: UpdateSelectedAgencyUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return UpdateSelectedAgencyUseCase(userRepo: userRepo)
    }
    
    DIContainer.shared.register(type: GetUserIDUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetUserIDUseCase(userRepo: userRepo)
    }
    
    // MARK: - PushNotification UseCase Dependency
    DIContainer.shared.register(type: FetchNotificationSettingUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return FetchNotificationSettingUseCase(userRepo: userRepo)
    }

    DIContainer.shared.register(type: UpdateNotificationSettingUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return UpdateNotificationSettingUseCase(userRepo: userRepo)
    }

    // MARK: - Auth UseCase Dependency
    DIContainer.shared.register(type: AutoSignUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      let versionRepo = VersionRepository(networkManager: networkManager)
      let notificationRepo = NotificationRepository(networkManager: networkManager, localStorage: localStorage)
      return AutoSignUseCase(userRepo: userRepo, versionRepo: versionRepo, notificationRepo: notificationRepo)
    }
    
    DIContainer.shared.register(type: DeleteUserUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      let notificationRepo = NotificationRepository(networkManager: networkManager, localStorage: localStorage)
      return DeleteUserUseCase(userRepo: userRepo, notificationRepo: notificationRepo)
    }
    
    DIContainer.shared.register(type: LogoutUseCaseInterface.self) {
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      let notificationRepo = NotificationRepository(networkManager: networkManager, localStorage: localStorage)
      return LogoutUseCase(userRepo: userRepo, notificationRepo: notificationRepo)
    }
    
    DIContainer.shared.register(type: SignUpUseCaseInterface.self) {
      let signRepo = SignRepository(networkManager: networkManager, localStorage: localStorage)
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      let notificationRepo = NotificationRepository(networkManager: networkManager, localStorage: localStorage)
      return SignUpUseCase(signRepo: signRepo, userRepo: userRepo, notificationRepo: notificationRepo)
    }
    
    DIContainer.shared.register(type: GetRecentLoginInfoUseCaseInterface.self) {
      let signRepo = SignRepository(networkManager: networkManager, localStorage: localStorage)
      return GetRecentLoginInfoUseCase(signRepo: signRepo)
    }
    
    // MARK: - Agency UseCase Dependency
    DIContainer.shared.register(type: ChangeMemberRoleUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return ChangeMemberRoleUseCase(repo: agencyRepo)
    }

    DIContainer.shared.register(type: ConfirmCertificateCodeUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return ConfirmCertificateCodeUseCase(agencyRepo: agencyRepo, userRepo: userRepo)
    }

    DIContainer.shared.register(type: CreateAgencyUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return CreateAgencyUseCase(repo: agencyRepo)
    }

    DIContainer.shared.register(type: DeleteAgencyUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      let userRepo = UserRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return DeleteAgencyUseCase(agencyRepo: agencyRepo, userRepo: userRepo, widgetRefreshController: widgetRefreshController)
    }

    DIContainer.shared.register(type: GetInvitationCodeUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetInvitationCodeUseCase(repo: agencyRepo)
    }

    DIContainer.shared.register(type: GetMemberListUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetMemberListUseCase(repo: agencyRepo)
    }

    DIContainer.shared.register(type: GetMyAgencyUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetMyAgencyUseCase(repo: agencyRepo)
    }

    DIContainer.shared.register(type: KickoutMemberUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return KickoutMemberUseCase(repo: agencyRepo)
    }

    DIContainer.shared.register(type: ReissueCodeUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return ReissueCodeUseCase(repo: agencyRepo)
    }
    
    DIContainer.shared.register(type: GetCategoriesUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return GetCategoriesUseCase(repo: agencyRepo)
    }
    
    DIContainer.shared.register(type: DeleteCategoryUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return DeleteCategoryUseCase(repo: agencyRepo)
    }
    
    DIContainer.shared.register(type: CreateCategoryUseCaseInterface.self) {
      let agencyRepo = AgencyRepository(networkManager: networkManager, localStorage: localStorage, memoryCache: memoryCache)
      return CreateCategoryUseCase(repo: agencyRepo)
    }
    
    // MARK: - Ledger UseCase Dependency
    DIContainer.shared.register(type: CreateLedgerUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return CreateLedgerUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: DeleteDocumentUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return DeleteDocumentUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: DeleteImageUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return DeleteImageUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: DeleteLedgerUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return DeleteLedgerUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: GetLedgerDateRangeUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return GetLedgerDateRangeUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: GetLedgerDetailUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return GetLedgerDetailUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: GetLedgerListUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return GetLedgerListUseCase(ledgerRepo: ledgerRepo, widgetRefreshController: widgetRefreshController)
    }

    DIContainer.shared.register(type: SaveLedgerDateRangeUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return SaveLedgerDateRangeUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: UpdateLedgerUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return UpdateLedgerUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: UploadDocumentUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return UploadDocumentUseCase(ledgerRepo: ledgerRepo)
    }

    DIContainer.shared.register(type: UploadImageUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return UploadImageUseCase(ledgerRepo: ledgerRepo)
    }
    
    DIContainer.shared.register(type: GetReportUseCaseInterface.self) {
      let ledgerRepo = LedgerRepository(networkManager: networkManager, localStorage: localStorage)
      return GetReportUseCase(ledgerRepo: ledgerRepo)
    }
    
    // MARK: - Coordinator Dependency
    DIContainer.shared.register(type: MyPageCoordinatorInterface.self) {
      return MyPageCoordinator()
    }
    
    DIContainer.shared.register(type: CreateAgencyCoordinatorInterface.self) {
      return CreateAgencyCoordinator()
    }
    
    DIContainer.shared.register(type: JoinAgencyCoordinatorInterface.self) {
      return JoinAgencyCoordinator()
    }
    
    DIContainer.shared.register(type: LedgerCoordinatorInterface.self) {
      return LedgerCoordinator(contentFormatter: contentFormatter)
    }
    
    DIContainer.shared.register(type: CreateManualLedgerCoordinatorInterface.self) {
      return CreateManualLedgerCoordinator(contentFormatter: contentFormatter)
    }
  }
}
