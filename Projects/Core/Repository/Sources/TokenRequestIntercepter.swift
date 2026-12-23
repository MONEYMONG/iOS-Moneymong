import UIKit

import BaseDomain
import MMNetworkInterface
import MMStorageInterface
import Utility

import Alamofire

public final class TokenRequestIntercepter: RequestInterceptor {
  private let localStorage: LocalStorageInterface
  private let tokenRepository: TokenRepositoryInterface

  public init(
    localStorage: LocalStorageInterface,
    tokenRepository: TokenRepositoryInterface
  ) {
    self.localStorage = localStorage
    self.tokenRepository = tokenRepository
  }

  public func adapt(
    _ urlRequest: URLRequest,
    for session: Session,
    completion: @escaping (Result<URLRequest, Error>) -> Void
  ) {
    // 빌드 구성(#if DEBUG)이 아니라 현재 연결된 서버 기준으로 판단한다.
    // Release + dev 서버(QA) 빌드에서도 토큰이 붙어야 한다.
    guard urlRequest.url?.absoluteString.hasPrefix(Config.webBase + "/") == true,
          let accessToken = localStorage.accessToken
    else {
      completion(.success(urlRequest))
      return
    }
    
    // 로그인
    if urlRequest.url?.absoluteString.hasSuffix("/users") == true {
      completion(.success(urlRequest))
      return
    }
    
    // 로그아웃
    if urlRequest.url?.absoluteString.hasSuffix("/tokens") == true {
      completion(.success(urlRequest))
      return
    }
    
    // 토큰 재발급
    if urlRequest.url?.absoluteString.hasSuffix("/tokens") == true {
      completion(.success(urlRequest))
      return
    }
    
    //Check Version
    if urlRequest.url?.absoluteString.hasSuffix("/version") == true {
      completion(.success(urlRequest))
      return
    }

    var urlRequest = urlRequest
    urlRequest.setValue("Bearer " + accessToken, forHTTPHeaderField: "Authorization")
    completion(.success(urlRequest))
  }

  public func retry(
    _ request: Request,
    for session: Session,
    dueTo error: Error,
    completion: @escaping (RetryResult) -> Void
  ) {
    guard let response = request.task?.response as? HTTPURLResponse,
          response.statusCode == 401,
          request.request?.url?.absoluteString.hasSuffix("/tokens") == false else {
      completion(.doNotRetryWithError(error))
      return
    }
    Task {
      do {
        try await tokenRepository.token()
        completion(.retry)
      } catch {
        localStorage.removeAll()
        completion(.doNotRetryWithError(error))
      }
    }
  }
}
