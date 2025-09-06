//
//  CustomFunctionView.h
//   
//
//  Created by Tony Stark on 2022/2/24.
//  Copyright © 2022 xiongmaitech. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol CustomFunctionPopViewDelegate <NSObject>

-(void)customFunctionPopViewCancel;

@end

NS_ASSUME_NONNULL_BEGIN

@interface CustomFunctionPopView : UIView

@property (nonatomic, weak) id <CustomFunctionPopViewDelegate> delegate;
@property (nonatomic) UIView *line;
@property (nonatomic) UIButton *btnCancel;
@property (nonatomic,strong) UIView *bgContent;

@property (nonatomic, assign) BOOL showView;
@property (nonatomic) UIView *backView;

-(void)show;
-(void)dismiss;
-(void)forceDismiss;

@end

NS_ASSUME_NONNULL_END
