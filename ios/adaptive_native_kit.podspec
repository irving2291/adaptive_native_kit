Pod::Spec.new do |s|
  s.name             = 'adaptive_native_kit'
  s.version          = '0.13.0'
  s.summary          = 'Adaptive native UI for Flutter: iOS 26 Liquid Glass and Android Material 3.'
  s.description      = <<-DESC
Native Liquid Glass components for Flutter on iOS 26+: grouped glass buttons
with sectioned menus inside one capsule. The other controls come from
cupertino_native_better.
                       DESC
  s.homepage         = 'https://github.com/irving2291/adaptive_native_kit'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'irving2291' => 'irving2291@users.noreply.github.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.0'
end
