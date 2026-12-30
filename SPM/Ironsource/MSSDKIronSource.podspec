Pod::Spec.new do |s|
  s.name = 'MSSDKIronSource'
  s.version = '5.0.1'
  s.summary = 'MSSDK with ironSource LevelPlay mediation and its iOS adapters.'
  s.homepage = 'https://github.com/Avid-ly/iOS-MSSDK-Ironsource'
  s.author = { 'steve' => '909476821@qq.com' }
  s.license = { :type => 'MIT', :text => <<~'LICENSE' }
    Copyright (c) 2017 steve <steve.liu@holaverse.com>

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in
    all copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
    THE SOFTWARE.
  LICENSE
  s.source = { :git => 'https://github.com/Avid-ly/iOS-MSSDK-Ironsource.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'

  s.dependency 'MSSDK', '5.0.1.0'
  s.dependency 'IronSourceSDK', '9.4.1.0'
  s.dependency 'IronSourceAppLovinAdapter', '5.7.0.0'
  s.dependency 'IronSourceChartboostAdapter', '5.4.0.0'
  s.dependency 'IronSourceFacebookAdapter', '5.3.0.0'
  s.dependency 'IronSourceFyberAdapter', '5.8.0.0'
  s.dependency 'IronSourceAdMobAdapter', '5.10.0.0'
  s.dependency 'IronSourceInMobiAdapter', '5.7.0.0'
  s.dependency 'IronSourceMintegralAdapter', '5.18.0.0'
  s.dependency 'IronSourcePangleAdapter', '5.28.0.0'
  s.dependency 'IronSourceUnityAdsAdapter', '5.8.0.0'
  s.dependency 'IronSourceVungleAdapter', '5.10.0.0'
  s.dependency 'IronSourceBidMachineAdapter', '5.7.0.0'
  s.dependency 'IronSourceBigoAdapter', '5.9.0.0'
end
