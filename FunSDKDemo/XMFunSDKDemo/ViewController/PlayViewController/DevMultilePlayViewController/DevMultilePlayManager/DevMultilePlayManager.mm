//
//  MultileMediaplayerControl.m
//  FunSDKDemo
//
//  Created by zhang on 2024/10/24.
//  Copyright © 2024 zhang. All rights reserved.
//

#import "DevMultilePlayManager.h"

@implementation DevMultilePlayManager

- (void)startPlay {
    self.player = FUN_MediaRealPlayEx(self.msgHandle, self.devID.UTF8String,self.channel, self.stream, 0, (__bridge LP_WND_OBJ)self.renderWnd, self.channel);
}
@end
