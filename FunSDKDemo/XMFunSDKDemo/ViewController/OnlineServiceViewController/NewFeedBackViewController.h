//
//  NewFeedBackViewController.h
//   
//
//  Created by wujiangbo on 2021/3/27.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewFeedBackViewController : UIViewController

@property (nonatomic, assign) BOOL isTab;
/** 是否隐藏tabbar */
@property (nonatomic, assign) BOOL tabbarHiddenEnable;

@end



@interface NewFeedBackContentView: UIView

@end


NS_ASSUME_NONNULL_END
