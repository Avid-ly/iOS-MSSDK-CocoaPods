Pod::Spec.new do |s|
  s.name = 'MSSDKAdMob'
  s.version = '5.0.1'
  s.summary = 'MSSDK with Google AdMob mediation and its iOS adapters.'
  s.homepage = 'https://github.com/Avid-ly/iOS-MSSDK-Admob'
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
  s.source = { :git => 'https://github.com/Avid-ly/iOS-MSSDK-Admob.git', :tag => s.version.to_s }
  s.ios.deployment_target = '13.0'

  s.dependency 'MSSDK', '5.0.1.0'
  s.dependency 'Google-Mobile-Ads-SDK', '13.3.0'
  s.dependency 'GoogleMobileAdsMediationAppLovin', '13.6.3.0'
  s.dependency 'GoogleMobileAdsMediationChartboost', '9.12.0.1.1'
  s.dependency 'GoogleMobileAdsMediationFacebook', '6.21.1.1'
  s.dependency 'GoogleMobileAdsMediationFyber', '8.4.7.1.1'
  s.dependency 'GoogleMobileAdsMediationInMobi', '11.3.0.0.1'
  s.dependency 'GoogleMobileAdsMediationIronSource', '9.4.1.0.1.1'
  s.dependency 'GoogleMobileAdsMediationUnity', '4.18.1.0'
  s.dependency 'GoogleMobileAdsMediationVungle', '7.7.4.0'
  s.dependency 'GoogleMobileAdsMediationPangle', '8.1.0.6.0'
  s.dependency 'GoogleMobileAdsMediationMintegral', '8.1.5.0'
  s.dependency 'GoogleMobileAdsMediationMoloco', '4.6.1.1.1'
  s.dependency 'GoogleMobileAdsMediationBidMachine', '3.7.1.0.1'
end
