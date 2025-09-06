//
//  CustomFunctionView.m
//   
//
//  Created by Tony Stark on 2022/2/24.
//  Copyright © 2022 xiongmaitech. All rights reserved.
//

#import "CustomFunctionPopView.h"
#import "UIView+Layout.h"
#import "UIColor+Util.h"
#import <Masonry/Masonry.h>
#import "AppDelegate.h"

@interface CustomFunctionPopView () <UIGestureRecognizerDelegate>

@property (nonatomic,strong) UIView *bgBlack;

@end
@implementation CustomFunctionPopView

-(instancetype)init {
    self = [super init];

    if (self) {
        _showView = NO;

    }
    return self;
}


-(instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];

    self.backgroundColor = [UIColor clearColor];
    
    [self addSubview:self.bgBlack];
    [self addSubview:self.bgContent];
    [self.bgContent addSubview:self.line];
    [self.bgContent addSubview:self.btnCancel];
    
    [self.bgBlack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self.bgContent mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self);
        make.right.equalTo(self);
        make.bottom.equalTo(self);
        make.top.equalTo(self.self);
    }];

    
    [self.btnCancel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self);
        make.right.equalTo(self);
        make.bottom.equalTo(self);
        make.height.offset(IS_IPHONE_FullScreen?65:40);
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self);
        make.right.equalTo(self);
        make.bottom.equalTo(self.btnCancel.mas_top);
        make.height.offset(1);
    }];
    
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction:)];
    tap.delegate = self;
    [self addGestureRecognizer:tap];

    return self;
}

-(BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    if (![touch.view isEqual:self.bgContent]) {
        return NO;
    }

    return  YES;
}

- (void)tapAction:(UITapGestureRecognizer *)sender{
    [self dismiss];
}


-(UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = [UIColor colorWithRed:238/255.0 green:238/255.0 blue:238/255.0 alpha:1];
    }
    return _line;
}

-(UIButton *)btnCancel {
    if (!_btnCancel) {
        _btnCancel = [UIButton buttonWithType:UIButtonTypeSystem];
        _btnCancel.backgroundColor = [UIColor whiteColor];
        [_btnCancel setTitle:TS("cancel") forState:UIControlStateNormal];
        [_btnCancel setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
        [_btnCancel addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
    }
    return _btnCancel;
}

-(void)show {
    AppDelegate *appDelegate = (AppDelegate *)[UIApplication sharedApplication].delegate;
    UIWindow *window = appDelegate.window;
    
    if(self.showView == NO)
    {
        self.showView = YES;
        [window addSubview:self];
        [self mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(window);
        }];
    }
    
    [self setNeedsLayout];
    [self layoutIfNeeded];
}

-(void)dismiss {
    [self removeFromSuperview];
    self.showView = NO;

    if (self.delegate && [self.delegate respondsToSelector:@selector(customFunctionPopViewCancel)]) {
        [self.delegate customFunctionPopViewCancel];
    }
}

- (void)forceDismiss{
    [self removeFromSuperview];
    self.showView = NO;
}

#pragma mark 视图单击事件
-(void)onSingleTapGesture:(id)sender{
    [self dismiss];
}

//MARK: - LazyLoad
- (UIView *)bgBlack{
    if (!_bgBlack) {
        _bgBlack = [[UIView alloc] init];
        _bgBlack.backgroundColor = [UIColor blackColor];
        _bgBlack.alpha = 0.3;
    }
    
    return _bgBlack;
}

- (UIView *)bgContent{
    if (!_bgContent) {
        _bgContent = [[UIView alloc] init];
        _bgContent.backgroundColor = [UIColor clearColor];
    }
    
    return _bgContent;
}

@end
