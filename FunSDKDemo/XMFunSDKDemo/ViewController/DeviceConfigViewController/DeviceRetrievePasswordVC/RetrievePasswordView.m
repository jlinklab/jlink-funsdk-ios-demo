//
//  RetrievePasswordView.m
//   
//
//  Created by Tony Stark on 2021/10/8.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "RetrievePasswordView.h"
#import <Masonry/Masonry.h>
#import "NSString+Utils.h"

@interface RetrievePasswordView () <UITextFieldDelegate>

@property (nonatomic,strong) UIScrollView *containerView;

@end
@implementation RetrievePasswordView

- (instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.containerView];
        [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tap];
    }
    
    return self;
}

- (void)setTitleLabel:(UILabel *)label name:(NSString *)name{
    label.font = [UIFont systemFontOfSize:13];
    label.text = name;
    label.textColor = [UIColor colorWithRed:151/255.0 green:151/255.0 blue:151/255.0 alpha:1.0];
}

- (void)refreshViewWithType:(RetrievePasswordViewType)type{
    if (type == RetrievePassword_Question) {
        [self.containerView addSubview:self.methodViewQuestion];
        self.methodViewQuestion.frame = CGRectMake(0, 0, SCREEN_WIDTH, 365);
        [self setTitleLabel:self.lbTitleQuestion name:[NSString stringWithFormat:@"%@1:%@",TS("TR_Method"),TS("TR_Answer_Security_Question")]];
    }else if (type == RetrievePassword_QRCode){
        [self.containerView addSubview:self.methodViewQRCode];
        self.methodViewQRCode.frame = CGRectMake(0, 0, SCREEN_WIDTH, 150);
        [self setTitleLabel:self.lbTitleQRCode name:[NSString stringWithFormat:@"%@1:%@",TS("TR_Method"),TS("TR_Get_Verification_Retrieve_Password")]];
    }else{
        [self.containerView addSubview:self.methodViewQuestion];
        self.methodViewQuestion.frame = CGRectMake(0, 0, SCREEN_WIDTH, 365);
        
        [self.containerView addSubview:self.methodViewQRCode];
        self.methodViewQRCode.frame = CGRectMake(0, 365, SCREEN_WIDTH, 150);
        
        [self setTitleLabel:self.lbTitleQuestion name:[NSString stringWithFormat:@"%@1:%@",TS("TR_Method"),TS("TR_Answer_Security_Question")]];
        [self setTitleLabel:self.lbTitleQRCode name:[NSString stringWithFormat:@"%@2:%@",TS("TR_Method"),TS("TR_Get_Verification_Retrieve_Password")]];
    }
}

- (void)btnQRCodeClicked{
    if (self.CodeButtonClickAction) {
        self.CodeButtonClickAction();
    }
}

- (void)tapAction{
    [self.tfAnswer1 resignFirstResponder];
    [self.tfAnswer2 resignFirstResponder];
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
    
//MARK: - LazyLoad
- (UIScrollView *)containerView{
    if (!_containerView) {
        _containerView = [[UIScrollView alloc] initWithFrame:CGRectZero];
    }
    
    return _containerView;
}

- (UIView *)methodViewQuestion{
    if (!_methodViewQuestion) {
        _methodViewQuestion = [[UIView alloc] initWithFrame:CGRectZero];
        
        [_methodViewQuestion addSubview:self.lbTitleQuestion];
        self.lbTitleQuestion.frame = CGRectMake(25.5,19.5,SCREEN_WIDTH - 51,15);
        
        UILabel *lbQ1 = [[UILabel alloc] initWithFrame:CGRectMake(25.5,CGRectGetMaxY(self.lbTitleQuestion.frame) + 14.5,200,18)];
        lbQ1.font = [UIFont systemFontOfSize:13];
        lbQ1.text = [NSString stringWithFormat:@"%@1",TS("TR_Question")];
        [_methodViewQuestion addSubview:lbQ1];
        
        [_methodViewQuestion addSubview:self.tfAnswer1];
        self.tfAnswer1.frame = CGRectMake(14.5,CGRectGetMaxY(lbQ1.frame) + 12.5,SCREEN_WIDTH - 29,42);
        
        UILabel *lbQ2 = [[UILabel alloc] initWithFrame:CGRectMake(25.5,CGRectGetMaxY(self.tfAnswer1.frame) + 16,200,18)];
        lbQ2.font = [UIFont systemFontOfSize:13];
        lbQ2.text = [NSString stringWithFormat:@"%@2",TS("TR_Question")];
        [_methodViewQuestion addSubview:lbQ2];
        
        [_methodViewQuestion addSubview:self.tfAnswer2];
        self.tfAnswer2.frame = CGRectMake(14.5,CGRectGetMaxY(lbQ2.frame) + 12.5,SCREEN_WIDTH - 29,42);
        
        [_methodViewQuestion addSubview:self.tfNewPassword];
        self.tfNewPassword.frame = CGRectMake(14.5,CGRectGetMaxY(self.tfAnswer2.frame) + 10,SCREEN_WIDTH - 29,42);
    
        [_methodViewQuestion addSubview:self.lbNewPwdTips];
        self.lbNewPwdTips.frame = CGRectMake(14.5,CGRectGetMaxY(self.tfNewPassword.frame) + 5,SCREEN_WIDTH - 29,20);
        
        [_methodViewQuestion addSubview:self.tfConfirmPassword];
        self.tfConfirmPassword.frame = CGRectMake(14.5,CGRectGetMaxY(self.lbNewPwdTips.frame) + 10,SCREEN_WIDTH - 29,42);
        
        UILabel *lbPasswordRuleTip = [[UILabel alloc] initWithFrame:CGRectMake(26.5,CGRectGetMaxY(self.tfConfirmPassword.frame) + 10,SCREEN_WIDTH - 53,13)];
        lbPasswordRuleTip.text = TS("DevPwdInputTip");
        lbPasswordRuleTip.font = [UIFont systemFontOfSize:13];
        [_methodViewQuestion addSubview:lbPasswordRuleTip];
    }
    
    return _methodViewQuestion;
}

- (UILabel *)lbTitleQuestion{
    if (!_lbTitleQuestion) {
        _lbTitleQuestion = [[UILabel alloc] init];
        _lbTitleQuestion.font = [UIFont systemFontOfSize:10];
    }
    
    return _lbTitleQuestion;
}

- (UITextField *)tfAnswer1{
    if (!_tfAnswer1) {
        _tfAnswer1 = [[UITextField alloc] initWithFrame:CGRectZero];
        _tfAnswer1.layer.borderColor = [UIColor colorWithRed:185/255.0 green:185/255.0 blue:185/255.0 alpha:1.0].CGColor;
        _tfAnswer1.layer.borderWidth = 0.5;
        _tfAnswer1.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _tfAnswer1.layer.cornerRadius = 7.5;
        [_tfAnswer1 setFont:[UIFont systemFontOfSize:13]];
        [_tfAnswer1 setLeftView:[[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)]];
        _tfAnswer1.leftViewMode = UITextFieldViewModeAlways;
        _tfAnswer1.delegate = self;
    }
    
    return _tfAnswer1;
}

- (UITextField *)tfAnswer2{
    if (!_tfAnswer2) {
        _tfAnswer2 = [[UITextField alloc] initWithFrame:CGRectZero];
        _tfAnswer2.layer.borderColor = [UIColor colorWithRed:185/255.0 green:185/255.0 blue:185/255.0 alpha:1.0].CGColor;
        _tfAnswer2.layer.borderWidth = 0.5;
        _tfAnswer2.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _tfAnswer2.layer.cornerRadius = 7.5;
        [_tfAnswer2 setFont:[UIFont systemFontOfSize:13]];
        [_tfAnswer2 setLeftView:[[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, 20)]];
        _tfAnswer2.leftViewMode = UITextFieldViewModeAlways;
        _tfAnswer2.delegate = self;
    }
    
    return _tfAnswer2;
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

- (UIView *)methodViewQRCode{
    if (!_methodViewQRCode) {
        _methodViewQRCode = [[UIView alloc] initWithFrame:CGRectZero];
        
        [_methodViewQRCode addSubview:self.lbTitleQRCode];
        self.lbTitleQRCode.frame = CGRectMake(25.5,20,SCREEN_WIDTH - 60,15);
        
        [_methodViewQRCode addSubview:self.btnQRCode];
        self.btnQRCode.frame = CGRectMake(14.5, CGRectGetMaxY(self.lbTitleQRCode.frame) + 12.5, SCREEN_WIDTH - 29, 42);
    }
    
    return _methodViewQRCode;
}

- (UILabel *)lbTitleQRCode{
    if (!_lbTitleQRCode) {
        _lbTitleQRCode = [[UILabel alloc] initWithFrame:CGRectZero];
        _lbTitleQRCode.font = [UIFont systemFontOfSize:10];
    }
    
    return _lbTitleQRCode;
}

- (UIButton *)btnQRCode{
    if (!_btnQRCode) {
        _btnQRCode = [UIButton buttonWithType:UIButtonTypeSystem];
        _btnQRCode.layer.borderColor = [UIColor colorWithRed:185/255.0 green:185/255.0 blue:185/255.0 alpha:1.0].CGColor;
        _btnQRCode.layer.borderWidth = 0.5;
        _btnQRCode.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _btnQRCode.layer.cornerRadius = 7.5;
        UILabel *lbTitle = [[UILabel alloc] init];
        lbTitle.userInteractionEnabled = NO;
        lbTitle.numberOfLines = 2;
        lbTitle.text = TS("TR_Get_Verification_Retrieve_Password");
        lbTitle.font = [UIFont systemFontOfSize:15];
        lbTitle.textColor = [UIColor colorWithRed:90/255.0 green:90/255.0 blue:90/255.0 alpha:1.0];
        [_btnQRCode addSubview:lbTitle];
        
        UIImageView *arrow = [[UIImageView alloc] initWithFrame:CGRectZero];
        arrow.userInteractionEnabled = NO;
        arrow.image = [UIImage imageNamed:@"arrow_right_black"];
        [_btnQRCode addSubview:arrow];
        
        [lbTitle mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(@23.5);
            make.height.equalTo(_btnQRCode);
            make.right.equalTo(arrow.mas_left);
            make.centerY.equalTo(_btnQRCode);
        }];
        
        [arrow mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@8.33);
            make.height.equalTo(@12.5);
            make.centerY.equalTo(_btnQRCode);
            make.right.mas_equalTo(-14.5);
        }];
        
        [_btnQRCode addTarget:self action:@selector(btnQRCodeClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    
    return _btnQRCode;
}

- (UILabel *)lbNewPwdTips{
    if (!_lbNewPwdTips) {
        _lbNewPwdTips = [[UILabel alloc] init];
        _lbNewPwdTips.font = [UIFont systemFontOfSize:14];
    }
    
    return _lbNewPwdTips;
}

@end
