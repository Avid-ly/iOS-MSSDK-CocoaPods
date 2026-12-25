#!/usr/bin/env ruby
# Build a game that links a single package. Do not call initSDK or request ads.
require 'fileutils'
require 'open3'
require 'tmpdir'
require 'xcodeproj'

$stdout.sync = true

def run(*command)
  output, result = Open3.capture2e(*command)
  unless result.success?
    warn output.lines.grep(/error:|Undefined symbols/).first(10).join
    abort output.lines.last(15).map { |l| l[0,300] }.join("\n")
  end
  output.strip
end

def create_game(repo, product, network, bundle_id)
  project = Xcodeproj::Project.new('Game.xcodeproj')
  target = project.new_target(:application, 'Game', :ios, '13.0')
  target.build_configurations.each do |config|
    config.build_settings.merge!(
      'PRODUCT_BUNDLE_IDENTIFIER' => bundle_id, 'GENERATE_INFOPLIST_FILE' => 'YES',
      'CLANG_ENABLE_MODULES' => 'YES', 'SWIFT_VERSION' => '5.0',
      'LD_RUNPATH_SEARCH_PATHS' => '$(inherited) @executable_path/Frameworks'
    )
  end
  ref = project.new(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
  ref.relative_path = repo
  project.root_object.package_references << ref
  dependency = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  dependency.package = ref
  dependency.product_name = product
  target.package_product_dependencies << dependency
  link = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  link.product_ref = dependency
  target.frameworks_build_phase.files << link
  # Pass class names at runtime. Compiler references in the host can mask dead stripping.
  File.write('main.m', <<~OBJC)
    #import <MSSDK/MSSDK.h>
    @import #{product};
    int main(int argc, char **argv) {
        @autoreleasepool {
            if (![[MSSDK sdkNetwork] isEqualToString:@"#{network}"]) return 1;
            if ([[MSSDK sdkNetwork] isEqualToString:@"Ironsource"]) {
                // Only the test host calls Bigo's own bundle lookup.
                Class bigo = NSClassFromString(@"BGAdBundleUtils");
                if (![bigo respondsToSelector:NSSelectorFromString(@"getBigoBundlePath")]) return 3;
                NSString *path = [bigo valueForKey:@"getBigoBundlePath"];
                if (![path isKindOfClass:NSString.class] || ![path hasPrefix:NSBundle.mainBundle.bundlePath]) return 5;
                for (NSString *file in @[@"mraid.js", @"bigo_ad_arrow_right.png"]) {
                    if (![NSData dataWithContentsOfFile:[path stringByAppendingPathComponent:file]].length) return 6;
                }
                id provider = [NSClassFromString(@"MACSwiftBundleProvider") new];
                NSBundle *ads = [provider valueForKey:@"provideBundle"];
                if (![ads URLForResource:@"YSText-Regular" withExtension:@"ttf"]) return 4;
            }
            for (int i = 1; i < argc; ++i) {
                if (!NSClassFromString([NSString stringWithUTF8String:argv[i]])) {
                    printf("Missing %s\\n", argv[i]);
                    return 2;
                }
            }
            printf("PASS #{network} %d %s\\n", argc - 1, [MSSDK sdkVersion].UTF8String);
            return 0;
        }
    }
  OBJC
  File.write('Consumer.swift', "import MSSDK\nfunc version() -> String? { MSSDK.sdkVersion() }\n")
  %w[main.m Consumer.swift].each { |f| target.source_build_phase.add_file_reference(project.new_file(f)) }
  project.save
  scheme = Xcodeproj::XCScheme.new
  scheme.configure_with_targets(target, target, launch_target: true)
  scheme.save_as(project.path, 'Game', true)
end

networks = { 'Admob' => 'Admob', 'Max' => 'MAX', 'Ironsource' => 'Ironsource' }
names = ARGV.empty? ? networks.keys : ARGV
abort "Expected one or more of #{networks.keys.join(', ')}" unless (names - networks.keys).empty?
sim = run('xcrun', 'simctl', 'create', "MSSDK-SPM-#{Process.pid}",
          'com.apple.CoreSimulator.SimDeviceType.iPhone-16').lines.last.strip
begin
  run('xcrun', 'simctl', 'bootstatus', sim, '-b')
  names.each do |name|
    repo = File.expand_path("../../iOS-MSSDK-#{name}-SPM", __dir__)
    puts run('python3', File.join(__dir__, 'release.py'), 'check', name)
    source = Dir[File.join(repo, 'Sources/*/AdapterLinks.c')].fetch(0)
    product = File.basename(File.dirname(source))
    refs = File.read(source).scan(/^RETAIN_CLASS\((\w+)\);$/).flatten
    bundle_id = "com.mssdk.check.#{name.downcase}"
    Dir.mktmpdir('mssdk-spm-') do |tmp|
      Dir.chdir(tmp) do
        create_game(repo, product, networks.fetch(name), bundle_id)
        build = ['xcodebuild', '-project', 'Game.xcodeproj', '-scheme', 'Game',
                 '-configuration', 'Release', '-derivedDataPath', 'build',
                 '-clonedSourcePackagesDirPath', File.join(repo, '.build'),
                 '-jobs', '5', 'DEBUG_INFORMATION_FORMAT=dwarf', 'ARCHS=arm64', 'CODE_SIGNING_ALLOWED=NO', 'COMPILER_INDEX_STORE_ENABLE=NO']
        lock = File.join(repo, 'Package.resolved')
        if File.exist?(lock)
          dir = 'Game.xcodeproj/project.xcworkspace/xcshareddata/swiftpm'
          FileUtils.mkdir_p(dir)
          FileUtils.cp(lock, dir)
          build.concat(%w[-skipPackageUpdates -disableAutomaticPackageResolution])
        end
        run(*build, '-destination', 'generic/platform=iOS Simulator', 'build')
        app = 'build/Build/Products/Release-iphonesimulator/Game.app'
        run('xcrun', 'simctl', 'install', sim, app)
        result = run('xcrun', 'simctl', 'launch', '--console', sim, bundle_id, *refs)
        passed = result.lines.find { |line| line.start_with?("PASS #{networks[name]} #{refs.size} ") }
        abort result unless passed
        puts "#{product} runtime passed, #{refs.size - 2} adapters"
        run(*build, '-destination', 'generic/platform=iOS', '-archivePath', 'Game.xcarchive',
            'OTHER_LDFLAGS=$(inherited) -ObjC', 'archive')
        app = 'Game.xcarchive/Products/Applications/Game.app'
        abort 'Missing core privacy manifest' unless File.file?(File.join(app, 'Frameworks/MSSDK.framework/PrivacyInfo.xcprivacy'))
        abort 'Missing Pangle resources' if Dir[File.join(app, '**/PAGAdSDK.bundle')].empty?
        if name == 'Ironsource'
          bigo = File.join(app, 'Frameworks/BigoADS.framework')
          bundle = File.join(bigo, 'BigoADSRes.bundle')
          abort 'Unexpected Bigo resources' unless Dir[File.join(app, '**/BigoADSRes.bundle')] == [bundle]
          abort 'Missing Bigo privacy manifest' unless File.size?(File.join(bigo, 'PrivacyInfo.xcprivacy'))
          %w[mraid.js bigo_ad_arrow_right.png].each do |file|
            abort "Missing Bigo #{file}" unless File.size?(File.join(bundle, file))
          end
        end
        puts "#{product} Release archive passed"
      end
    end
  end
ensure
  system('xcrun', 'simctl', 'delete', sim)
end
