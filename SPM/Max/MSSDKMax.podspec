Pod::Spec.new do |s|
  s.name = 'MSSDKMax'
  s.version = '5.0.1'
  s.summary = 'MSSDK with AppLovin MAX mediation and its iOS adapters.'
  s.homepage = 'https://github.com/Avid-ly/iOS-MSSDK-Max'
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
  s.source = { :git => 'https://github.com/Avid-ly/iOS-MSSDK-Max.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'

  s.dependency 'MSSDK', '5.0.1.0'
  s.dependency 'AppLovinSDK', '13.6.2'
  s.dependency 'AppLovinMediationGoogleAdapter', '13.3.0.0'
  s.dependency 'AppLovinMediationGoogleAdManagerAdapter', '13.3.0.0'
  s.dependency 'AppLovinMediationIronSourceAdapter', '9.4.1.0.0'
  s.dependency 'AppLovinMediationFacebookAdapter', '6.21.1.0'
  s.dependency 'AppLovinMediationChartboostAdapter', '9.12.0.0'
  s.dependency 'AppLovinMediationFyberAdapter', '8.4.7.0'
  s.dependency 'AppLovinMediationInMobiAdapter', '11.3.0.0'
  s.dependency 'AppLovinMediationUnityAdsAdapter', '4.18.1.0'
  s.dependency 'AppLovinMediationVungleAdapter', '7.7.3.0'
  s.dependency 'AppLovinMediationByteDanceAdapter', '8.0.0.8.0'
  s.dependency 'AppLovinMediationMintegralAdapter', '8.1.3.0.0'
  s.dependency 'AppLovinMediationBidMachineAdapter', '3.6.1.0.0'
  s.dependency 'AppLovinMediationMolocoAdapter', '4.6.1.1'
  s.dependency 'AppLovinMediationBigoAdsAdapter', '5.1.2.0'
end
