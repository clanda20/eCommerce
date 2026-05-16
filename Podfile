platform :ios, '15.0'

inhibit_all_warnings!

firebase_version = '12.13.0'

def shared_pods(firebase_version)
    pod 'Firebase/CoreOnly', firebase_version
    pod 'Firebase/Auth', firebase_version
    pod 'Firebase/Firestore', firebase_version
    pod 'Firebase/Storage', firebase_version
    pod 'Firebase/Functions', firebase_version
    pod 'Kingfisher', '8.9.0'

    pod 'FirebaseAppCheckInterop', firebase_version, :modular_headers => true
    pod 'FirebaseAuthInterop', firebase_version, :modular_headers => true
    pod 'FirebaseCoreInternal', firebase_version, :modular_headers => true
    pod 'FirebaseFirestoreInternal', firebase_version, :modular_headers => true
    pod 'FirebaseMessagingInterop', firebase_version, :modular_headers => true
    pod 'GoogleUtilities', '8.1.0', :modular_headers => true
    pod 'RecaptchaInterop', '101.0.0', :modular_headers => true
end

target 'eCommerce' do
    shared_pods(firebase_version)
end

target 'eCommerceAdmin' do
    shared_pods(firebase_version)
    pod 'IQKeyboardManagerSwift', '8.0.1'
end

post_install do |installer|
    installer.pods_project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
        end
    end

    Dir.glob(File.join(__dir__, 'Pods/Target Support Files/Pods-*/*.xcconfig')).each do |path|
        contents = File.read(path)
        contents = contents.gsub(' -weak_framework "FirebaseFirestoreInternal"', '')
        File.write(path, contents)
    end
end
