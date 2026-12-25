// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import Flutter
import UIKit

// #docregion swift-class
private class GolubetsApiImplementation: ExampleHostApi {
  func getHostLanguage() throws -> String {
    return "Swift"
  }

  func add(_ a: Int64, to b: Int64) throws -> Int64 {
    if a < 0 || b < 0 {
      throw GolubetsError(code: "code", message: "message", details: "details")
    }
    return a + b
  }

  func sendMessage(message: MessageData, completion: @escaping (Result<Bool, Error>) -> Void) {
    if message.code == Code.one {
      completion(.failure(GolubetsError(code: "code", message: "message", details: "details")))
      return
    }
    completion(.success(true))
  }

  /// Unlike implementations on other platforms, this function does not throw any exceptions
  /// because the `@Async(type: AsyncType.await(isSwiftThrows: false))` annotation was specified.
  func sendMessageModernAsync(message: MessageData) async -> Bool {
    return !Thread.isMainThread
  }

  func sendMessageModernAsyncThrows(message: MessageData) async throws -> Bool {
    if message.code == .one {
      return !Thread.isMainThread
    }

    throw GolubetsError(code: "code", message: "message", details: "details")
  }
}

// #enddocregion swift-class

// #docregion swift-class-flutter
private class GolubetsFlutterApi {
  var flutterAPI: MessageFlutterApi

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterAPI = MessageFlutterApi(binaryMessenger: binaryMessenger)
  }

  func callFlutterMethod(
    aString aStringArg: String?, completion: @escaping (Result<String, GolubetsError>) -> Void
  ) {
    flutterAPI.flutterMethod(aString: aStringArg) {
      completion($0)
    }
  }
}

// #enddocregion swift-class-flutter

// #docregion swift-class-event
<<<<<<< HEAD
class EventListener: StreamEventsStreamHandler {
  var eventSink: GolubetsEventSink<PlatformEvent>?

  override func onListen(withArguments arguments: Any?, sink: GolubetsEventSink<PlatformEvent>) {
    eventSink = sink
  }

  func onIntEvent(event: Int64) {
    if let eventSink = eventSink {
      eventSink.success(.intEvent(data: event))
||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
class EventListener: StreamEventsStreamHandler {
  var eventSink: PigeonEventSink<PlatformEvent>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<PlatformEvent>) {
    eventSink = sink
  }

  func onIntEvent(event: Int64) {
    if let eventSink = eventSink {
      eventSink.success(IntEvent(data: event))
=======
private class EventStreamImplementation: EventStreamHostApi {
  func streamEvents() -> AsyncThrowingStream<PlatformEvent, Error> {
    AsyncThrowingStream { continuation in
      let task = Task {
        for count: Int64 in 0..<100 {
          if Task.isCancelled { break }
          if (count % 2) == 0 {
            continuation.yield(IntEvent(data: count))
          } else {
            continuation.yield(StringEvent(data: String(count)))
          }
          try? await Task.sleep(nanoseconds: 1_000_000_000)
        }
        continuation.finish()
      }
      continuation.onTermination = { _ in task.cancel() }
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
    }
  }
<<<<<<< HEAD

  func onStringEvent(event: String) {
    if let eventSink = eventSink {
      eventSink.success(.stringEvent(data: event))
    }
  }

  func onEmptyEvent() {
    if let eventSink = eventSink {
      eventSink.success(.emptyEvent)
    }
  }

  func onEventsDone() {
    eventSink?.endOfStream()
    eventSink = nil
  }
||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089

  func onStringEvent(event: String) {
    if let eventSink = eventSink {
      eventSink.success(StringEvent(data: event))
    }
  }

  func onEventsDone() {
    eventSink?.endOfStream()
    eventSink = nil
  }
=======
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
}

// #enddocregion swift-class-event

<<<<<<< HEAD
func sendEvents(_ eventListener: EventListener) {
  var timer: Timer?
  var count: Int64 = 0
  timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
    DispatchQueue.main.async {
      if count >= 100 {
        eventListener.onEventsDone()
        timer?.invalidate()
      } else {
        if (count % 2) == 0 {
          eventListener.onIntEvent(event: Int64(count))
        } else if (count % 5) == 0 {
          eventListener.onEmptyEvent()
        } else {
          eventListener.onStringEvent(event: String(count))
        }
        count += 1
      }
    }
  }
}

||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
func sendEvents(_ eventListener: EventListener) {
  var timer: Timer?
  var count: Int64 = 0
  timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
    DispatchQueue.main.async {
      if count >= 100 {
        eventListener.onEventsDone()
        timer?.invalidate()
      } else {
        if (count % 2) == 0 {
          eventListener.onIntEvent(event: Int64(count))
        } else {
          eventListener.onStringEvent(event: String(count))
        }
        count += 1
      }
    }
  }
}

=======
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let api = GolubetsApiImplementation()
    let binaryMessenger = engineBridge.applicationRegistrar.messenger()
    ExampleHostApiSetup.setUp(binaryMessenger: binaryMessenger, api: api)
    // #docregion swift-init-event
    EventStreamHostApiSetup.setUp(
      binaryMessenger: binaryMessenger, api: EventStreamImplementation())
    // #enddocregion swift-init-event
  }
}
