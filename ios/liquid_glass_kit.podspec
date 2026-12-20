Pod::Spec.new do |s|
  s.name             = 'liquid_glass_kit'
  s.version          = '0.4.0'
  s.summary          = 'Liquid Glass components for Flutter (iOS 26+), with fallbacks.'
  s.description      = <<-DESC
Native Liquid Glass components for Flutter on iOS 26+: grouped glass buttons
with sectioned menus inside one capsule. The other controls come from
cupertino_native_better.
                       DESC
  s.homepage         = 'https://github.com/irving2291/liquid_glass_kit'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'irving2291' => 'irving2291@users.noreply.github.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.0'
end
