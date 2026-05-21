Pod::Spec.new do |s|
  s.name             = 'volc_speech_engine'
  s.version          = '1.0.0'
  s.summary          = 'Flutter plugin for Volcengine Speech Engine Dialog SDK'
  s.description      = <<-DESC
Provides real-time end-to-end voice dialogue capabilities based on
the Doubao speech model with low-latency bidirectional streaming
voice interaction for iOS.
                       DESC
  s.homepage         = 'https://github.com/Fi2zz/flutter_volc_speech_engine'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Fi2zz' => 'fi2zz@github.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency       'Flutter'
  s.platform         = :ios, '12.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.0'

  # Volcengine Speech Engine SDK
  s.dependency       'SpeechEngineToB', '0.0.14.6.1-bugfix'
  s.dependency       'SocketRocket', '0.6.1'
end
