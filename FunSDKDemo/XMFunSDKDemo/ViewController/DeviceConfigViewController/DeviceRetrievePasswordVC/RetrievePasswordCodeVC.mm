//
//  RetrievePasswordCodeVC.m
//   
//
//  Created by Tony Stark on 2021/10/9.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "RetrievePasswordCodeVC.h"
#import "RetrievePasswordCodeView.h"
#import <FunSDK/FunSDK.h>
#import "DeviceManager.h"

@interface RetrievePasswordCodeVC ()

@property (nonatomic,strong) RetrievePasswordCodeView *retrievePasswordCodeView;

@property (nonatomic,strong) UIButton *btnReset;

@end

@implementation RetrievePasswordCodeVC

- (void)viewDidLoad{
    [super viewDidLoad];
    
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.navigationController.navigationBar.translucent = NO;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    
    [self myConfigNav];
    
    [self.view addSubview:self.retrievePasswordCodeView];
    [self.retrievePasswordCodeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    [self.view addSubview:self.btnReset];
    [self.btnReset mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self).mas_offset(-35);
        make.left.equalTo(self.view).mas_offset(14.5);
        make.right.equalTo(self.view).mas_offset(-14.5);
        make.height.equalTo(@42);
    }];
    
    if (self.code.length > 0) {
        self.retrievePasswordCodeView.tfCode.text = self.code;
    }else{
        [self.retrievePasswordCodeView.tfCode becomeFirstResponder];
    }
    if (self.codeTip.length > 0) {
        self.retrievePasswordCodeView.lbTipCode.text = self.codeTip;
    }
}

//MARK: - ConfigNav
- (void)myConfigNav{
    self.navigationItem.title = TS("TR_Retrieve_Device_Password");
    
    UIButton *leftBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    leftBtn.frame = CGRectMake(0, 0, 32, 32);
    [leftBtn setImage:[[UIImage imageNamed:@"nav_back_black"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [leftBtn addTarget:self action:@selector(btnBackClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *leftBarBtn = [[UIBarButtonItem alloc] initWithCustomView:leftBtn];
    
    self.navigationItem.leftBarButtonItem = leftBarBtn;
}

//MARK: - EventAction
- (void)btnBackClicked{
    [self.navigationController popViewControllerAnimated:YES];
}
    
- (void)btnResetClicked{
    NSString *code = self.retrievePasswordCodeView.tfCode.text;
    if (code.length <= 0) {
        [SVProgressHUD showErrorWithStatus:TS("input_code")];
        return;
    }
    
    NSString *password = self.retrievePasswordCodeView.tfNewPassword.text;
    NSString *pwdConfirm = self.retrievePasswordCodeView.tfConfirmPassword.text;
    
    if (![password isEqualToString:pwdConfirm]) {
        [SVProgressHUD showErrorWithStatus:TS("pass_notsame")];
        return;
    }
    
    [SVProgressHUD show];
    __weak typeof(self) weakSelf = self;
    [self.retrievePasswordManager checkCode:code devID:self.devID completed:^(int result) {
        if (result >= 0) {
            [weakSelf.retrievePasswordManager resetPassword:password completed:^(int result) {
                if (result >= 0) {
                    char szUser[128] = {0};
                    FUN_DevGetLocalUserName(weakSelf.devID.UTF8String, szUser);
                    [[DeviceManager getInstance] changeDeviceUserNamePasswordLocal:weakSelf.devID userName:OCSTR(szUser) password:password];
                    [SVProgressHUD showSuccessWithStatus:TS("Reset_S")];
                    if (weakSelf.ResetPasswordSuccessAction) {
                        weakSelf.ResetPasswordSuccessAction();
                    }
                }else{
                    [MessageUI ShowErrorInt:result];
                }
            }];
        }else{
            [MessageUI ShowErrorInt:result];
        }
    }];
}

//MARK: - LazyLoad
- (RetrievePasswordCodeView *)retrievePasswordCodeView{
    if (!_retrievePasswordCodeView) {
        _retrievePasswordCodeView = [[RetrievePasswordCodeView alloc] init];
    }
    
    return _retrievePasswordCodeView;
}

- (UIButton *)btnReset{
    if (!_btnReset) {
        _btnReset = [UIButton buttonWithType:UIButtonTypeSystem];
        _btnReset.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:1.0];
        _btnReset.layer.cornerRadius = 7.5;
        _btnReset.layer.borderWidth = 0.5;
        _btnReset.titleLabel.font = [UIFont systemFontOfSize:15];
        [_btnReset setTitle:TS("TR_Reset_Password") forState:UIControlStateNormal];
        [_btnReset setTitleColor:GlobalMainColor forState:UIControlStateNormal];
        [_btnReset addTarget:self action:@selector(btnResetClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    
    return _btnReset;
}

@end
