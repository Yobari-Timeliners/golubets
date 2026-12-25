// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

package dev.flutter.pigeon_example_app

<<<<<<< HEAD
import EmptyEvent
||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
=======
import EventStreamHostApi
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
import ExampleHostApi
import FlutterError
import GolubetsEventSink
import IntEvent
import MessageData
import MessageFlutterApi
import PlatformEvent
import StringEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.plugins.FlutterPlugin
<<<<<<< HEAD
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
=======
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b

// #docregion kotlin-class
private class PigeonApiImplementation : ExampleHostApi {
  override fun getHostLanguage(): String {
    return "Kotlin"
  }

  override fun add(a: Long, b: Long): Long {
    if (a < 0L || b < 0L) {
      throw FlutterError("code", "message", "details")
    }
    return a + b
  }

  override fun sendMessage(message: MessageData, callback: (Result<Boolean>) -> Unit) {
    if (message.code == Code.ONE) {
      callback(Result.failure(FlutterError("code", "message", "details")))
      return
    }
    callback(Result.success(true))
  }

  override suspend fun sendMessageModernAsync(message: MessageData): Boolean {
    if (message.code == Code.ONE) {
      throw FlutterError("code", "message", "details")
    }

    return Thread.currentThread() != Looper.getMainLooper().getThread()
  }

  override suspend fun sendMessageModernAsyncThrows(message: MessageData): Boolean {
    if (message.code == Code.ONE) {
      return Thread.currentThread() != Looper.getMainLooper().getThread()
    }

    throw FlutterError("code", "message", "details")
  }
}
// #enddocregion kotlin-class

// #docregion kotlin-class-flutter
private class PigeonFlutterApi(binding: FlutterPlugin.FlutterPluginBinding) {
  var flutterApi: MessageFlutterApi? = null

  init {
    flutterApi = MessageFlutterApi(binding.binaryMessenger)
  }

  fun callFlutterMethod(aString: String, callback: (Result<String>) -> Unit) {
    flutterApi!!.flutterMethod(aString) { echo -> callback(echo) }
  }
}
// #enddocregion kotlin-class-flutter

// #docregion kotlin-class-event
<<<<<<< HEAD
class EventListener : StreamEventsStreamHandler() {
  private var eventSink: GolubetsEventSink<PlatformEvent>? = null

  override fun onListen(p0: Any?, sink: GolubetsEventSink<PlatformEvent>) {
    eventSink = sink
  }

  fun onIntEvent(event: Long) {
    eventSink?.success(IntEvent(data = event))
  }

  fun onStringEvent(event: String) {
    eventSink?.success(StringEvent(data = event))
  }

  fun onEmptyEvent() {
    eventSink?.success(EmptyEvent())
  }

  fun onEventsDone() {
    eventSink?.endOfStream()
    eventSink = null
||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
class EventListener : StreamEventsStreamHandler() {
  private var eventSink: PigeonEventSink<PlatformEvent>? = null

  override fun onListen(p0: Any?, sink: PigeonEventSink<PlatformEvent>) {
    eventSink = sink
  }

  fun onIntEvent(event: Long) {
    eventSink?.success(IntEvent(data = event))
  }

  fun onStringEvent(event: String) {
    eventSink?.success(StringEvent(data = event))
  }

  fun onEventsDone() {
    eventSink?.endOfStream()
    eventSink = null
=======
private class EventStreamImplementation : EventStreamHostApi {
  override fun streamEvents(): Flow<PlatformEvent> = flow {
    for (count in 0L until 100L) {
      if (count % 2L == 0L) {
        emit(IntEvent(data = count))
      } else {
        emit(StringEvent(data = count.toString()))
      }
      delay(1000)
    }
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
  }
}
// #enddocregion kotlin-class-event

<<<<<<< HEAD
fun sendEvents(eventListener: EventListener) {
  val handler = Handler(Looper.getMainLooper())
  var count: Int = 0
  val r: Runnable =
      object : Runnable {
        override fun run() {
          if (count >= 100) {
            handler.post { eventListener.onEventsDone() }
          } else {
            if (count % 2 == 0) {
              handler.post {
                eventListener.onIntEvent(count.toLong())
                count++
              }
            } else if (count % 5 == 0) {
              handler.post {
                eventListener.onEmptyEvent()
                count++
              }
            } else {
              handler.post {
                eventListener.onStringEvent(count.toString())
                count++
              }
            }
            handler.postDelayed(this, 1000)
          }
        }
      }
  handler.post(r)
}

||||||| 1799e4bd21d8f48e80fd843d2d84495c91ba6089
fun sendEvents(eventListener: EventListener) {
  val handler = Handler(Looper.getMainLooper())
  var count: Int = 0
  val r: Runnable =
      object : Runnable {
        override fun run() {
          if (count >= 100) {
            handler.post { eventListener.onEventsDone() }
          } else {
            if (count % 2 == 0) {
              handler.post {
                eventListener.onIntEvent(count.toLong())
                count++
              }
            } else {
              handler.post {
                eventListener.onStringEvent(count.toString())
                count++
              }
            }
            handler.postDelayed(this, 1000)
          }
        }
      }
  handler.post(r)
}

=======
>>>>>>> c9f867f4665e58b9e2cba58db70c2e893db08b3b
class MainActivity : FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    val api = PigeonApiImplementation()
    ExampleHostApi.setUp(
        flutterEngine.dartExecutor.binaryMessenger,
        api,
        coroutineScope = CoroutineScope(Dispatchers.IO + SupervisorJob()))
    // #docregion kotlin-init-event
    EventStreamHostApi.setUp(
        flutterEngine.dartExecutor.binaryMessenger, EventStreamImplementation())
    // #enddocregion kotlin-init-event
  }
}
