//
//  CZUnReadMsgService.m
//   iCSee
//
//  Created by coderXY on 2023/8/9.
//  Copyright © 2023 xiongmaitech. All rights reserved.
//

#import "CZUnReadMsgService.h"

/// 查询客服未读消息数
#define ReqUrl_Customer_UnReadMessage @"/api/open/problem/customer/unReadMessage.do"     //如有定制请替换实际接口地址


@implementation CZUnReadMsgService

+ (instancetype)shareInstance{
    static CZUnReadMsgService *service = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        service = [[CZUnReadMsgService alloc] init];
    });
    return service;
}

+ (void)queryUnreadMsgWithDeviceData:(NSArray *)deviceData completion:(void(^)(NSNumber *count, NSError *error))completion{
    [[CZUnReadMsgService shareInstance] queryUnreadMsgWithDeviceData:deviceData completion:completion];
}


- (void)queryUnreadMsgWithDeviceData:(NSArray *)deviceData completion:(void(^)(NSNumber *count, NSError *error))completion{
    
    //请替换实际域名
    NSString *httpUrl = @"https://app-support.jftech.com";
    NSMutableString *reqUrl = [NSMutableString stringWithString:httpUrl];
    [reqUrl appendString:ReqUrl_Customer_UnReadMessage];
    NSMutableDictionary *dic = [NSMutableDictionary dictionary];
    dic[@"userId"] = [[LoginShowControl getInstance] getLoginUserId];
    dic[@"deviceData"] = deviceData;

    NSDictionary *dicInfo = [[NSBundle mainBundle] infoDictionary];
    dic[@"packageName"] = [dicInfo objectForKey:@"CFBundleIdentifier"];

    __block void(^callback)(NSNumber *count, NSError *error) = completion;
    [self queryUnReadMessageWithUrl:reqUrl httpMethod:@"POST" bodyDic:dic completion:^(id repObj, NSError *error) {
        if([repObj isKindOfClass:[NSDictionary class]]){
            NSDictionary *infoDic = repObj;
            if(!infoDic || infoDic.count <= 0){
                if(callback){
                    callback(nil, error);
                    callback = nil;
                }
                return;
            }
            if([infoDic[@"code"] intValue] == 2000){
                NSNumber *replyUnreadCount = infoDic[@"data"][@"replyUnreadCount"];
                if(callback){
                    callback(replyUnreadCount, nil);
                    callback = nil;
                }
            }else{
                if(callback){
                    callback(nil, error);
                    callback = nil;
                }
            }
        }
    }];
}

- (void)queryUnReadMessageWithUrl:(NSString *)urlStr httpMethod:(NSString *)method bodyDic:(NSDictionary *)dic completion:(void(^)(id repObj, NSError *error))completion{

    NSURL *url = [NSURL URLWithString:urlStr];
    //创建可变的请求对象
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    //修改请求方法为POST
    request.HTTPMethod = method;
    //设置HTTPHeader
    [request setValue:@"application/json"  forHTTPHeaderField:@"Content-Type"];
    NSString * bodyString = [NSString convertToJSONData:dic];
    request.HTTPBody = [bodyString dataUsingEncoding:NSUTF8StringEncoding];
    
    NSURLSessionDataTask *dataTask = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            //8.解析数据
            if (!data) {
                if (completion) {
                    completion(nil, error);
                }
                return ;
            }
            NSString *str = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            NSData *transformData = [str dataUsingEncoding:NSUTF8StringEncoding];
            NSDictionary *dict = [NSJSONSerialization JSONObjectWithData:transformData options:NSJSONReadingMutableLeaves error:nil];
            if (!dict) {
                if (completion) {
                    completion(nil, error);
                }
                return;
            }
            if (completion) {
                completion(dict, nil);
            }
        });
    }];
    //7.执行任务
    [dataTask resume];
}



@end
