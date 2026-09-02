//
//  JFService.h
//  JFFoundation
//
//  Created by coderXY on 2023/9/9.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface JFService : NSObject

/// 获取加密key
/// @param appSecret 开发平台的appSecret
+ (NSString *)secretKeyWithAppSecret:(id)appSecret timeMillis:(NSString *)timeMillis;

//MARK: APP通用解密
+ (NSString *)decodeAesWithString:(NSString *)str secretKey:(NSString *)key;

@end

NS_ASSUME_NONNULL_END
