//
//  RetrievePasswordVC.m
//   
//
//  Created by Tony Stark on 2021/10/8.
//  Copyright © 2021 xiongmaitech. All rights reserved.
//

#import "RetrievePasswordVC.h"
#import "RetrievePasswordView.h"
#import <Masonry/Masonry.h>
#import "DeviceRetrievePasswordManager.h"
#import "RetrievePasswordCodeVC.h"
#import "XMDeviceOrientationManager.h"
#import <FunSDK/FunSDK.h>
#import "DeviceManager.h"

@interface RetrievePasswordVC ()

@property (nonatomic,strong) RetrievePasswordView *retrievePasswordView;

@property (nonatomic,strong) DeviceRetrievePasswordManager *retrievePasswordManager;

@property (nonatomic,strong) UIButton *btnReset;

@end

@implementation RetrievePasswordVC

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    //强制竖屏
    [XMDeviceOrientationManager tryChangeDeviceOrientationPortrait];
}

- (void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    self.navigationItem.title = TS("TR_Retrieve_Device_Password");
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationItem.title = TS("TR_Retrieve_Device_Password");
    self.automaticallyAdjustsScrollViewInsets = NO;
    self.navigationController.navigationBar.translucent = NO;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    
    [self myConfigNav];
    
    [self.view addSubview:self.retrievePasswordView];
    [self.retrievePasswordView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    [self.view addSubview:self.btnReset];
    [self.btnReset mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self).mas_offset(-35);
        make.left.equalTo(self.view).mas_offset(14.5);
        make.right.equalTo(self.view).mas_offset(-14.5);
        make.height.equalTo(@42);
    }];
    
    [self getAllConfig];
}

//MARK: - ConfigNav
- (void)myConfigNav{
    UIButton *leftBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    leftBtn.frame = CGRectMake(0, 0, 32, 32);
    [leftBtn setImage:[[UIImage imageNamed:@"nav_back_black"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [leftBtn addTarget:self action:@selector(btnBackClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *leftBarBtn = [[UIBarButtonItem alloc] initWithCustomView:leftBtn];
    
    self.navigationItem.leftBarButtonItem = leftBarBtn;
}

- (void)getAllConfig{
    __weak typeof(self) weakSelf = self;
    DeviceObject *device = [[DeviceControl getInstance]GetDeviceObjectBySN:self.devID];
    if (device.iSupportQuestion == 1 && device.iSupportVerifyQRCode != 1) {
        [self.retrievePasswordView refreshViewWithType:RetrievePassword_Question];
        [SVProgressHUD show];
        [self.retrievePasswordManager requestQuestion:self.devID completed:^(int result, NSString * _Nonnull question1, NSString * _Nonnull question2) {
            if (result >= 0) {
                [SVProgressHUD dismiss];
                
                weakSelf.retrievePasswordView.tfAnswer1.placeholder = question1;
                weakSelf.retrievePasswordView.tfAnswer2.placeholder = question2;
            }else{
                [MessageUI ShowErrorInt:result];
            }
        }];
    }else if (device.iSupportQuestion != 1 && device.iSupportVerifyQRCode == 1){
        [self.retrievePasswordView refreshViewWithType:RetrievePassword_QRCode];
        self.btnReset.hidden = YES;
    }else if (device.iSupportQuestion == 1 && device.iSupportVerifyQRCode == 1){
        [self.retrievePasswordView refreshViewWithType:RetrievePassword_Question_QRCode];
    }
    if (device.iSupportQuestion == 1) {
        [SVProgressHUD show];
        [self.retrievePasswordManager requestQuestion:self.devID completed:^(int result, NSString * _Nonnull question1, NSString * _Nonnull question2) {
            if (result >= 0) {
                [SVProgressHUD dismiss];
                weakSelf.retrievePasswordView.tfAnswer1.placeholder = question1;
                weakSelf.retrievePasswordView.tfAnswer2.placeholder = question2;
            }else{
                [MessageUI ShowErrorInt:result];
            }
        }];
    }
}

//MARK: - EventAction
- (void)btnBackClicked{
    [self dismissViewControllerAnimated:YES completion:^{
        if (self.CancelRetrievePasswordAction) {
            self.CancelRetrievePasswordAction();
        }
    }];
}

- (void)btnResetClicked{
    NSString *answer1 = self.retrievePasswordView.tfAnswer1.text;
    NSString *answer2 = self.retrievePasswordView.tfAnswer2.text;
    if (!answer1) {
        answer1 = @"";
    }
    if (!answer2) {
        answer2 = @"";
    }
    if (answer1.length <= 0 || answer2.length <= 0) {
        [SVProgressHUD showErrorWithStatus:TS("TR_enter_answer")];
        return;
    }
    
    NSString *password = self.retrievePasswordView.tfNewPassword.text;
    NSString *pwdConfirm = self.retrievePasswordView.tfConfirmPassword.text;

    if (![password isEqualToString:pwdConfirm]) {
        [SVProgressHUD showErrorWithStatus:TS("pass_notsame")];
        return;
    }
    
    [SVProgressHUD show];
    __weak typeof(self) weakSelf = self;
    [self.retrievePasswordManager checkQuestionAnswers:@[answer1,answer2] devID:self.devID completed:^(int result) {
        if (result >= 0) {
            [weakSelf.retrievePasswordManager resetPassword:password completed:^(int result) {
                if (result >= 0) {
                    char szUser[128] = {0};
                    FUN_DevGetLocalUserName(weakSelf.devID.UTF8String, szUser);
                    [[DeviceManager getInstance] changeDeviceUserNamePasswordLocal:weakSelf.devID userName:OCSTR(szUser) password:password];
                    
                    [SVProgressHUD showSuccessWithStatus:TS("Reset_S")];
                    [weakSelf btnBackClicked];
                }else{
                    
                    [MessageUI ShowErrorInt:result];
                }
            }];
        }else{
            
            [MessageUI ShowErrorInt:result];
        }
    }];
}

- (void)btnCodeClicked{
    __weak typeof(self) weakSelf = self;
    [SVProgressHUD show];
    [self.retrievePasswordManager requestVerificationCode:self.devID completed:^(int result,NSString *code,NSString *codeTip) {
        if (result >= 0) {
            [SVProgressHUD dismiss];
            RetrievePasswordCodeVC *vc = [[RetrievePasswordCodeVC alloc] init];
            vc.devID = weakSelf.devID;
            vc.retrievePasswordManager = weakSelf.retrievePasswordManager;
            vc.code = code;
            vc.codeTip = codeTip;
            vc.ResetPasswordSuccessAction = ^{
                [weakSelf btnBackClicked];
            };
            [weakSelf.navigationController pushViewController:vc animated:YES];
        }else{
            [MessageUI ShowErrorInt:result];
        }
    }];
}

//MARK: - LazyLoad
- (RetrievePasswordView *)retrievePasswordView{
    if (!_retrievePasswordView) {
        _retrievePasswordView = [[RetrievePasswordView alloc] init];
        __weak typeof(self) weakSelf = self;
        _retrievePasswordView.CodeButtonClickAction = ^{
            [weakSelf btnCodeClicked];
        };
    }
    
    return _retrievePasswordView;
}

- (DeviceRetrievePasswordManager *)retrievePasswordManager{
    if (!_retrievePasswordManager) {
        _retrievePasswordManager = [[DeviceRetrievePasswordManager alloc] init];
    }
    
    return _retrievePasswordManager;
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
