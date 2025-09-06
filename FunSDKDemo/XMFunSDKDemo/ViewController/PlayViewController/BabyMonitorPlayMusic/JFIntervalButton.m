//
//  JFIntervalButton.m
//   iCSee
//
//  Created by kevin on 2024/9/29.
//  Copyright © 2024 xiongmaitech. All rights reserved.
//

#import "JFIntervalButton.h"
@interface JFIntervalButton ()


@property (nonatomic, assign) BOOL isIgnoreEvent; // 是否忽略事件

@end
@implementation JFIntervalButton
- (instancetype)initWithFrame:(CGRect)frame {
   self = [super initWithFrame:frame];
   if (self) {
       self.clickInterval = 0.5; // 默认间隔
       self.isIgnoreEvent = NO;
   }
   return self;
}

- (void)sendAction:(SEL)action to:(id)target forEvent:(UIEvent *)event {
   if (self.isIgnoreEvent) {
       return; // 如果在间隔时间内，则忽略事件
   }
   
   self.isIgnoreEvent = YES; // 标记为忽略事件
   [super sendAction:action to:target forEvent:event]; // 发送事件

   // 在间隔时间后恢复为可以响应事件
   dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(self.clickInterval * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
       self.isIgnoreEvent = NO;
   });
}
/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
