//
//  RetrievePasswordCodeView.m
//   
//
//  Created by Tony Stark on 2021/10/9.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "RetrievePasswordCodeView.h"
#import "NSString+Utils.h"

@interface RetrievePasswordCodeView () <UITextFieldDelegate>

@end
@implementation RetrievePasswordCodeView

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.tfCode];
        self.tfCode.frame = CGRectMake(14.5, 16, SCREEN_WIDTH - 29, 42);
        
        self.lbTipCode = [[UILabel alloc] initWithFrame:CGRectMake(25.5,75.5,SCREEN_WIDTH - 51,13)];
        self.lbTipCode.font = [UIFont systemFontOfSize:13];
        self.lbTipCode.text = TS("input_code");
        self.lbTipCode.textColor = [UIColor colorWithRed:70/255.0 green:70/255.0 blue:70/255.0 alpha:1.0];
        [self addSubview:self.lbTipCode];
        
        [self addSubview:self.tfNewPassword];
        self.tfNewPassword.frame = CGRectMake(14.5, 113.5, SCREEN_WIDTH - 29, 42);
        
        [self addSubview:self.lbNewPwdTips];
        self.lbNewPwdTips.frame = CGRectMake(14.5, 160.5, SCREEN_WIDTH - 29, 20);
        
        [self addSubview:self.tfConfirmPassword];
        self.tfConfirmPassword.frame = CGRectMake(14.5, 190.5, SCREEN_WIDTH - 29, 42);
        
        UILabel *lbPasswordRuleTip = [[UILabel alloc] initWithFrame:CGRectMake(26.5,CGRectGetMaxY(self.tfConfirmPassword.frame) + 10,SCREEN_WIDTH - 53,13)];
        lbPasswordRuleTip.text = TS("DevPwdInputTip");
        lbPasswordRuleTip.font = [UIFont systemFontOfSize:13];
        [self addSubview:lbPasswordRuleTip];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tap];
    }
    
    return self;
}

- (void)tapAction{
    [self.tfCode resignFirstResponder];
    [self.tfNewPassword resignFirstResponder];
    [self.tfConfirmPassword resignFirstResponder];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    return [textField resignFirstResponder];
}

- (void)editChanged:(UITextField *)textField{
    NSString *content = textField.text;
    
    //根据当前输入密码显示密码强度
    if (textField == self.tfNewPassword) {
        NSString *tips = [NSString judgePasswordStrength:self.tfNewPassword.text];
        self.lbNewPwdTips.text = tips;
        self.lbNewPwdTips.textColor = UIColor.redColor;
        if(content.length == 0){
            self.lbNewPwdTips.text = @"";
        }
    }
}

- (UITextField *)tfCode{
    if (!_tfCode) {
        _tfCode = [[UITextField alloc] initWithFrame:CGRectZero];
        _tfCode.layer.borderColor = [UIColor colorWithRed:185/255.0 green:185/255.0 blue:185/255.0 alpha:1.0].CGColor;
        _tfCode.layer.borderWidth = 0.5;
        _tfCode.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _tfCode.layer.cornerRadius = 7.5;
        _tfCode.placeholder = TS("input_code");
        [_tfCode setFont:[UIFont systemFontOfSize:13]];
        [_tfCode setLeftView:[[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)]];
        _tfCode.leftViewMode = UITextFieldViewModeAlways;
        _tfCode.delegate = self;
        _tfCode.keyboardType = UIKeyboardTypePhonePad;
    }
    
    return _tfCode;
}

- (UITextField *)tfNewPassword{
    if (!_tfNewPassword) {
        _tfNewPassword = [[UITextField alloc] initWithFrame:CGRectZero];
        _tfNewPassword.layer.borderColor = [UIColor colorWithRed:185/255.0 green:185/255.0 blue:185/255.0 alpha:1.0].CGColor;
        _tfNewPassword.layer.borderWidth = 0.5;
        _tfNewPassword.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _tfNewPassword.layer.cornerRadius = 7.5;
        _tfNewPassword.placeholder = TS("set_new_psd");
        [_tfNewPassword setFont:[UIFont systemFontOfSize:13]];
        [_tfNewPassword setLeftView:[[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)]];
        _tfNewPassword.leftViewMode = UITextFieldViewModeAlways;
        _tfNewPassword.secureTextEntry = YES;
        if (@available(iOS 12.0, *)) {
            _tfNewPassword.textContentType = UITextContentTypeOneTimeCode;
        }
        _tfNewPassword.delegate = self;
        [_tfNewPassword addTarget:self action:@selector(editChanged:) forControlEvents:UIControlEventEditingChanged];
    }
    
    return _tfNewPassword;
}

- (UITextField *)tfConfirmPassword{
    if (!_tfConfirmPassword) {
        _tfConfirmPassword = [[UITextField alloc] initWithFrame:CGRectZero];
        _tfConfirmPassword.layer.borderColor = [UIColor colorWithRed:185/255.0 green:185/255.0 blue:185/255.0 alpha:1.0].CGColor;
        _tfConfirmPassword.layer.borderWidth = 0.5;
        _tfConfirmPassword.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _tfConfirmPassword.layer.cornerRadius = 7.5;
        _tfConfirmPassword.placeholder = TS("confirm_psd");
        [_tfConfirmPassword setFont:[UIFont systemFontOfSize:13]];
        [_tfConfirmPassword setLeftView:[[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)]];
        _tfConfirmPassword.leftViewMode = UITextFieldViewModeAlways;
        _tfConfirmPassword.secureTextEntry = YES;
        if (@available(iOS 12.0, *)) {
            _tfConfirmPassword.textContentType = UITextContentTypeOneTimeCode;
        }
        _tfConfirmPassword.delegate = self;
    }
    
    return _tfConfirmPassword;
}

- (UILabel *)lbNewPwdTips{
    if (!_lbNewPwdTips) {
        _lbNewPwdTips = [[UILabel alloc] init];
        _lbNewPwdTips.font = [UIFont systemFontOfSize:14];
    }
    
    return _lbNewPwdTips;
}

@end
