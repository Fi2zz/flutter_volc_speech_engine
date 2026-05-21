import Flutter
import UIKit
import SpeechEngine

/// Flutter plugin bridge for Volcengine Speech Engine iOS SDK.
///
/// Provides MethodChannel and EventChannel interfaces to expose
/// the native SpeechEngine API to Dart code.
public class VolcSpeechEnginePlugin: NSObject, FlutterPlugin {
    
    private static let methodChannel = "com.volcengine.speech_engine/methods"
    private static let eventChannel = "com.volcengine.speech_engine/events"
    
    private var engine: SpeechEngine?
    private var eventSink: FlutterEventSink?
    private var isInitialized = false
    
    // MARK: - FlutterPlugin
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = VolcSpeechEnginePlugin()
        
        let methodChannel = FlutterMethodChannel(
            name: methodChannel,
            binaryMessenger: registrar.messenger()
        )
        registrar.addMethodCallDelegate(instance, channel: methodChannel)
        
        let eventChannel = FlutterEventChannel(
            name: eventChannel,
            binaryMessenger: registrar.messenger()
        )
        eventChannel.setStreamHandler(instance)
    }
    
    // MARK: - MethodCallHandler
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "prepareEnvironment":
            handlePrepareEnvironment(result: result)
        case "createEngine":
            handleCreateEngine(result: result)
        case "setOptions":
            handleSetOptions(call: call, result: result)
        case "initEngine":
            handleInitEngine(result: result)
        case "sendDirective":
            handleSendDirective(call: call, result: result)
        case "feedAudio":
            handleFeedAudio(call: call, result: result)
        case "destroyEngine":
            handleDestroyEngine(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - Method Handlers
    
    private func handlePrepareEnvironment(result: @escaping FlutterResult) {
        let success = SpeechEngine.prepareEnvironment()
        if success {
            result(nil)
        } else {
            result(FlutterError(
                code: "PREPARE_ERROR",
                message: "Failed to prepare speech engine environment",
                details: nil
            ))
        }
    }
    
    private func handleCreateEngine(result: @escaping FlutterResult) {
        do {
            if engine != nil {
                throw PluginError.engineAlreadyExists
            }
            engine = SpeechEngine()
            try engine?.createEngine(withDelegate: self)
            result(nil)
        } catch PluginError.engineAlreadyExists {
            result(FlutterError(
                code: "ENGINE_EXISTS",
                message: "Engine already created. Destroy first.",
                details: nil
            ))
        } catch {
            result(FlutterError(
                code: "CREATE_ERROR",
                message: error.localizedDescription,
                details: nil
            ))
        }
    }
    
    private func handleSetOptions(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let options = call.arguments as? [String: Any] else {
            result(FlutterError(code: "INVALID_ARGS", message: "Options map is nil", details: nil))
            return
        }
        guard let engine = engine else {
            result(FlutterError(code: "NO_ENGINE", message: "Engine not created", details: nil))
            return
        }
        
        for (key, value) in options {
            switch value {
            case let stringValue as String:
                engine.setStringParam(stringValue, forKey: key)
            case let intValue as Int:
                engine.setIntParam(Int32(intValue), forKey: key)
            case let boolValue as Bool:
                engine.setBoolParam(boolValue, forKey: key)
            default:
                // Convert unsupported types to string
                engine.setStringParam("\(value)", forKey: key)
            }
        }
        
        result(nil)
    }
    
    private func handleInitEngine(result: @escaping FlutterResult) {
        guard let engine = engine else {
            result(FlutterError(code: "NO_ENGINE", message: "Engine not created", details: nil))
            return
        }
        
        let ret = engine.initEngine()
        if ret == SENoError {
            isInitialized = true
        }
        result(Int(ret.rawValue))
    }
    
    private func handleSendDirective(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let directive = args["directive"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "Directive is nil", details: nil))
            return
        }
        let params = args["params"] as? String
        
        guard let engine = engine else {
            result(FlutterError(code: "NO_ENGINE", message: "Engine not created", details: nil))
            return
        }
        
        let ret: SEEngineErrorCode
        if let params = params, !params.isEmpty {
            ret = engine.sendDirective(directive, data: params)
        } else {
            ret = engine.sendDirective(directive)
        }
        result(Int(ret.rawValue))
    }
    
    private func handleFeedAudio(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let buffer = args["buffer"] as? FlutterStandardTypedData else {
            result(FlutterError(code: "INVALID_ARGS", message: "Buffer is nil", details: nil))
            return
        }
        
        guard let engine = engine else {
            result(FlutterError(code: "NO_ENGINE", message: "Engine not created", details: nil))
            return
        }
        
        let data = buffer.data
        let ret = data.withUnsafeBytes { rawBuffer -> Int32 in
            guard let pointer = rawBuffer.bindMemory(to: Int16.self).baseAddress else {
                return -1
            }
            return engine.feedAudio(pointer, length: Int32(data.count / MemoryLayout<Int16>.size))
        }
        result(Int(ret))
    }
    
    private func handleDestroyEngine(result: @escaping FlutterResult) {
        destroyEngineInternal()
        result(nil)
    }
    
    // MARK: - Internal
    
    private func destroyEngineInternal() {
        isInitialized = false
        engine?.destroyEngine()
        engine = nil
        eventSink = nil
    }
    
    // MARK: - Plugin Errors
    
    private enum PluginError: Error {
        case engineAlreadyExists
    }
}

// MARK: - FlutterEventStreamHandler

extension VolcSpeechEnginePlugin: FlutterStreamHandler {
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}

// MARK: - SpeechEngineDelegate

extension VolcSpeechEnginePlugin: SpeechEngineDelegate {
    public func onMessage(withType type: SEMessageType, andData data: Data?) {
        let safeData = data ?? Data()
        let eventDict: [String: Any] = [
            "type": Int(type.rawValue),
            "data": Array(safeData)
        ]
        
        // Deliver on main thread for EventChannel
        DispatchQueue.main.async { [weak self] in
            self?.eventSink?(eventDict)
        }
    }
}
