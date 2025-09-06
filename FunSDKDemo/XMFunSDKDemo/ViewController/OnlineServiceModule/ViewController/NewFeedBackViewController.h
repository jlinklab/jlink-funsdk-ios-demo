//
//  NewFeedBackViewController.h
//   
//
//  Created by wujiangbo on 2021/3/27.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

/*
 客服系统
 1、在线客服系统功能（客户/客服 在线沟通功能，每个APP参数不同，必须要传入自己APP的参数。如果有特殊定制私有服务器，则域名也要修改）
 2、查询是否有新的客服系统消息，有客服回复消息时，可以提示用户
 3、反馈APP运行日志，用来排查客户问题，客服系统中点击发送日志时触发，客服发送的日志可以在开放平台后台管理中查看
 4、demo仅提供示例，请参考下列接口，传入对应参数后使用功能
 
 接口说明：
 1、进入客服系统：
 接口：https://app-support.jftech.com/h5/customH5/index.html#/?lang=&openUserId=&oemId=
说明：openuserId 为杰峰开放平台账号ID；oemId为主oemId,可在开放平台获取。
 2、上传日志接口：
 https://logsvr.xmcsrv.net/upload?os=&os_ver=&model=&app_name=&bundle_id=&app_ver=&user_id=&desc=&ques_type=
 3、未读消息数量接口：
 https://app-support.jftech.com/api/open/problem/customer/unReadMessage.do
 */

//请把这3个参数替换为定制APP的参数。如无定制私有客服系统服务器，则requrl可以不用改
#define reqUrl @"https://app-support.jftech.com/"
#define appuuid @"开放平台账号ID（UUID）,可在开放平台后台查看"
#define devOemID @"主oemId,可在开放平台后台查看，或联系客服人员询问"

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewFeedBackViewController : UIViewController

@end



@interface NewFeedBackContentView: UIView

@end


NS_ASSUME_NONNULL_END
