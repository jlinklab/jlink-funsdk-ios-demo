//
//  AlarmPeriodDetailController.h
//  XWorld
//
//  Created by dinglin on 2017/3/20.
//  Copyright © 2017年 jftech. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AlarmPeriodModel.h"


@interface AlarmPeriodDetailController : UIViewController
@property (nonatomic, copy) void (^backRefreshBlock)(void);
@property (nonatomic) AlarmPeriodModel *alarmPeriod;
@end
