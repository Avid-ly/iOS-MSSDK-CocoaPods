//
//  MSSDKVERSION.h
//  MeteorShowSDK
//
//  Created by steve on 2020/4/21.
//  Copyright © 2020 UPLTV Technology Co.,Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>

//sdk版本号
// sdkVersion 向 CP 返回带点的版本号。配置请求的 __sdk_ver 和埋点使用下方紧凑版本号。
#define MSSDKVERSIONSTRING  @"5.0.1.0"
#define MSSDKVERSION        @"5010"
// 子版本由紧凑版本号和构建号组成，例如 5010.1。打包时将 MSSDKBuild 与 Info.plist 的 CFBundleVersion 对齐。
#define MSSDKBuild          @"1"
#define MSSDKVERSIONAndBuild ([NSString stringWithFormat:@"%@.%@",MSSDKVERSION,MSSDKBuild])

