//
//  CZUnReadMsgService.h
//   iCSee
//
//  Created by coderXY on 2023/8/9.
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CZUnReadMsgService : NSObject

/// 请求未读消息数量
/// - Parameters:
///   - deviceData: 设备列表
///   Printing description of deviceData:
///<__NSArrayI_Transfer 0x2836e0360>(
///{
///    bossOemId = A85;
///    devId = b1e760ec3326xxxx;
///    oemId = A85;
///},
///{
///    bossOemId = 000;
///    devId = 0d8ea8277d9xxxx;
///    oemId = 000;
///},
///{
///    bossOemId = 000;
///    devId = 0e5a1fd29cxxxx;
///    oemId = 000;
///}
///)
///   - completion: 结果回调
+ (void)queryUnreadMsgWithDeviceData:(NSArray *)deviceData completion:(void(^)(NSNumber *count, NSError *error))completion;

@end

