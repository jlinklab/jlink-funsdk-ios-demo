//
//  LogUploadManager.h
//  XWorld_General
//
//  Created by Megatron on 2019/10/18.
//  Copyright © 2019 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/*
 日志上传管理者
 */
@interface LogUploadManager : NSObject
/** shareInstance */
+ (instancetype)shareInstance;
/// 日志上传
- (void)beginUploadLogDescription:(NSString *)description logEnable:(BOOL)logEnable questionType:(NSString *)questionType completion:(void (^)(BOOL complete))completion;

- (void)beginUploadLogDestURL:(NSString *)destURL description:(NSString *)description logEnable:(BOOL)logEnable questionType:(NSString *)questionType completion:(void (^)(BOOL complete))completion;

@end

NS_ASSUME_NONNULL_END
