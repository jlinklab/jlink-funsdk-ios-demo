//
//  CellNetworkSwitchingVC.m
//   iCSee
//
//  Created by liuzhangyong on 2025/12/11.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "CellNetworkSwitchingVC.h"
#import "CellNetworkCard.h"
#import "CellNetworkInfoManager.h"
#import <FunSDK/FunSDK.h>
#import "AppDelegate.h"
#import "JFWakeUpManager.h"
#import "CloudAbilityConfig.h"

@interface CellNetworkSwitchingVC ()<CloudStateRequestDelegate>

@property (nonatomic, strong) UIButton *btnNavBack;
/** 卡槽1*/
@property (nonatomic, strong) UILabel *lbCardSoltOne;
/** 卡片1*/
@property (nonatomic, strong) CellNetworkCard *cardOne;
/** 卡槽2*/
@property (nonatomic, strong) UILabel *lbCardSoltTwo;
/** 卡片2*/
@property (nonatomic, strong) CellNetworkCard *cardTwo;
/** 切卡说明*/
@property (nonatomic, strong) UILabel *lbHint;
/** 当前选中卡序号*/
@property (nonatomic, assign) int selectedCardIndex;
/** 低功耗唤醒配置管理器*/
@property (nonatomic, strong) JFWakeUpManager *wakeUpManager;
/** 卡流量配置管理器*/
@property (nonatomic, strong) CellNetworkInfoManager *cellNetworkInfoManager;
/** 切换返回成功时间点*/
@property (nonatomic, assign) long long switchingSuccessTimeStamp;
/** 第一张卡中心点*/
@property (nonatomic, assign) CGPoint point;

@property (nonatomic, strong) CloudAbilityConfig *abilityConfig;

@end

@implementation CellNetworkSwitchingVC

- (instancetype)init {
    self = [super init];
    if (self) {
        self.point = CGPointMake(-1000, -1000);
    }
    
    return self;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];

}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = UIColor.whiteColor;
  
    [SVProgressHUD show];
    [self getOEMIDInfo];
    WeakSelf(weakSelf);
    [self.wakeUpManager requestWakeUpDevice:self.devID completed:^(int result) {
        if (result >= 0) {
            [weakSelf.cellNetworkInfoManager request4GInfoWithDevice:weakSelf.devID timeOut:0 completed:^(int resultNetWorkInfo) {
                if (resultNetWorkInfo >= 0) {
                    [SVProgressHUD dismiss];
                    [weakSelf getConfigSuccessRefreshIndex:YES animated:NO];
                }else {
                    [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"request error:%d",result]];
                }
            }];
        }else {
            [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"唤醒失败: %d",result]];
        }
    }];
}

- (void)getOEMIDInfo {
    [SVProgressHUD show];
    if (_abilityConfig == nil) {
        _abilityConfig = [[CloudAbilityConfig alloc] init];
        _abilityConfig.delegate = self;
    }
    [_abilityConfig getCloudAbilityServer];
    [_abilityConfig getOEMInfo];
}

//获取云服务能力级回调
- (void)getCloudAbilityResult:(NSInteger)result {
    if (result < 0) {
        [MessageUI ShowError:TS("Error")];
    }
    [SVProgressHUD dismiss];
    [self getConfigSuccessRefreshIndex:YES animated:NO];
}

- (void)getConfigSuccessRefreshIndex:(BOOL)refreshIndex animated:(BOOL)animated {
    NSArray *iccids = [self.cellNetworkInfoManager listOfICCID];
    NSString *imei = [self.cellNetworkInfoManager iMEI];
    int signalLevel = [self.cellNetworkInfoManager signalLevel];
    if (refreshIndex) {
        self.selectedCardIndex = [self.cellNetworkInfoManager selectedCardSlotIndex];
    }
    int selectedIndex = self.selectedCardIndex;
    for (int i = 0; i < iccids.count; i++) {
        NSDictionary *dicInfo = [iccids objectAtIndex:i];
        NSString *iccid = [dicInfo objectForKey:@"ICCID"];
        // 非法卡不显示
        SIMCardType type = [self.abilityConfig getCellularCardType];
        BOOL supportCellular = [self.abilityConfig getCellularSupport];
        // 是否非法卡
        BOOL illegalCard = NO;
        // 当前卡是否已注销 即卡过期
        BOOL cancelOut = NO;
        if (supportCellular && type == SIMCard_Other) {
            // 非法卡
            // 最新逻辑没有非法卡概念
            // illegalCard = YES;
        }else if (supportCellular && (type == SIMCard_JF + 10 || type == SIMCard_Cooperation + 10 || type == SIMCard_Bind + 10)) {
            cancelOut = YES;
        }
        if (i == 0) {
            self.cardOne.IMEI = imei;
            self.cardOne.cardNumber = iccid;
            self.cardOne.cardType = [CellNetworkCard getCarrierFromICCID:iccid];
            self.cardOne.inUse = i == selectedIndex ? YES : NO;
            self.cardOne.hideSwitchButton = i == selectedIndex ? YES : NO;
            self.cardOne.illegalCard = illegalCard;
            self.cardOne.cancelOut = cancelOut;
            self.cardOne.index = 0;
            if (self.selectedCardIndex == 0 && refreshIndex) {
                self.cardOne.signalLevel = signalLevel;
            }
        }else {
            self.cardTwo.IMEI = imei;
            self.cardTwo.cardNumber = iccid;
            self.cardTwo.cardType = [CellNetworkCard getCarrierFromICCID:iccid];
            self.cardTwo.inUse = i == selectedIndex ? YES : NO;
            self.cardTwo.hideSwitchButton = i == selectedIndex ? YES : NO;
            self.cardTwo.illegalCard = illegalCard;
            self.cardTwo.cancelOut = cancelOut;
            self.cardTwo.index = 1;
            if (self.selectedCardIndex == 1 && refreshIndex) {
                self.cardTwo.signalLevel = signalLevel;
            }
        }
    }

    [self updateCardLabel];
    [UIView animateWithDuration:animated ? 0.5 : 0 delay:0 options:UIViewAnimationCurveEaseInOut animations:^{
        if (iccids.count <= 1) {
            [self.view addSubview:self.lbCardSoltOne];
            [self.lbCardSoltOne mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.view).mas_offset(20);
                make.top.equalTo(self.view).mas_offset(5+NavHeight);
                make.right.equalTo(self.view).mas_offset(-20);
                make.height.equalTo(@21);
            }];
            [self.view addSubview:self.cardOne];
            [self.cardOne mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.lbCardSoltOne.mas_bottom).mas_offset(5);
                make.left.equalTo(self.view).mas_offset(15);
                make.right.equalTo(self.view).mas_offset(-15);
                make.height.mas_equalTo(20 + 40 + 15 + 29.5 + 20 + 15 + 5 + 21 + 20);
            }];
            
            [self.view addSubview:self.lbHint];
            [self.lbHint mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.cardOne.mas_bottom).mas_offset(10);
                make.left.equalTo(self.view).mas_offset(15);
                make.right.equalTo(self.view).mas_offset(-15);
            }];
        }else {
            if (selectedIndex == 0) {
                [self.view addSubview:self.lbCardSoltOne];
                [self.lbCardSoltOne mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.view).mas_offset(20);
                    make.top.equalTo(self.view).mas_offset(5+NavHeight);
                    make.right.equalTo(self.view).mas_offset(-20);
                    make.height.equalTo(self.cardOne.cardNumber.length <= 0 ? 0 : @21);
                }];
                [self.view addSubview:self.cardOne];
                [self.cardOne mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.lbCardSoltOne.mas_bottom).mas_offset(5);
                    make.left.equalTo(self.view).mas_offset(15);
                    make.right.equalTo(self.view).mas_offset(-15);
                    make.height.mas_equalTo(self.cardOne.cardNumber.length <= 0 ? 0 : (20 + 40 + 15 + 29.5 + 20 + 15 + 5 + 21 + 20));
                }];
                
                [self.view addSubview:self.lbCardSoltTwo];
                [self.lbCardSoltTwo mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.view).mas_offset(20);
                    make.top.equalTo(self.cardOne.mas_bottom).mas_offset(20);
                    make.right.equalTo(self.view).mas_offset(-20);
                    make.height.equalTo(self.cardTwo.cardNumber.length <= 0 ? 0 : @21);
                }];
                [self.view addSubview:self.cardTwo];
                [self.cardTwo mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.lbCardSoltTwo.mas_bottom).mas_offset(5);
                    make.left.equalTo(self.view).mas_offset(15);
                    make.right.equalTo(self.view).mas_offset(-15);
                    make.height.mas_equalTo(self.cardTwo.cardNumber.length <= 0 ? 0 : (20 + 40 + 15 + 29.5 + 20 + 15 + 5 + 21 + 20));
                }];
                
                [self.view addSubview:self.lbHint];
                [self.lbHint mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.cardTwo.mas_bottom).mas_offset(10);
                    make.left.equalTo(self.view).mas_offset(15);
                    make.right.equalTo(self.view).mas_offset(-15);
                }];
            }else {
                [self.view addSubview:self.lbCardSoltTwo];
                [self.lbCardSoltTwo mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.view).mas_offset(20);
                    make.top.equalTo(self.view).mas_offset(5+NavHeight);
                    make.right.equalTo(self.view).mas_offset(-20);
                    make.height.equalTo(self.cardTwo.cardNumber.length <= 0 ? 0 : @21);
                }];
                [self.view addSubview:self.cardTwo];
                [self.cardTwo mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.lbCardSoltTwo.mas_bottom).mas_offset(5);
                    make.left.equalTo(self.view).mas_offset(15);
                    make.right.equalTo(self.view).mas_offset(-15);
                    make.height.mas_equalTo(self.cardTwo.cardNumber.length <= 0 ? 0 : (20 + 40 + 15 + 29.5 + 20 + 15 + 5 + 21 + 20));
                }];
                
                [self.view addSubview:self.lbCardSoltOne];
                [self.lbCardSoltOne mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.equalTo(self.view).mas_offset(20);
                    make.top.equalTo(self.cardTwo.mas_bottom).mas_offset(20);
                    make.right.equalTo(self.view).mas_offset(-20);
                    make.height.equalTo(self.cardOne.cardNumber.length <= 0 ? 0 : @21);
                }];
                [self.view addSubview:self.cardOne];
                [self.cardOne mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.lbCardSoltOne.mas_bottom).mas_offset(5);
                    make.left.equalTo(self.view).mas_offset(15);
                    make.right.equalTo(self.view).mas_offset(-15);
                    make.height.mas_equalTo(self.cardOne.cardNumber.length <= 0 ? 0 : (20 + 40 + 15 + 29.5 + 20 + 15 + 5 + 21 + 20));
                }];
                
                [self.view addSubview:self.lbHint];
                [self.lbHint mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.cardOne.mas_bottom).mas_offset(10);
                    make.left.equalTo(self.view).mas_offset(15);
                    make.right.equalTo(self.view).mas_offset(-15);
                }];
            }
            
            if (self.selectedCardIndex == 0) {
                [self.view bringSubviewToFront:self.cardOne];
            }else {
                [self.view bringSubviewToFront:self.cardTwo];
            }
            [self.view layoutIfNeeded];
        }
    } completion:^(BOOL finished) {
        if (self.point.x == -1000) {
            self.point = self.selectedCardIndex == 0 ? self.cardOne.center : self.cardTwo.center;
        }
    }];
}

//MARK: - LazyLoad
- (UIButton *)btnNavBack{
    if (!_btnNavBack) {
        _btnNavBack = [UIButton buttonWithType:UIButtonTypeSystem];
        _btnNavBack.frame = CGRectMake(0, 0, 32, 32);
        [_btnNavBack setImage:[[UIImage imageNamed:@"UserLoginView-back-nor"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
        [_btnNavBack setBackgroundImage:[UIImage imageWithImageName:@"UserLoginView-back-nor" imageColor:UIColor.lightGrayColor] forState:UIControlStateDisabled];
        [_btnNavBack addTarget:self action:@selector(btnBackClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    
    return _btnNavBack;
}

- (void)switchingCardWithIndex:(int)index {
    if (self.cardOne.switching || self.cardTwo.switching) {
        return;
    }
    
    WeakSelf(weakSelf);
    NSString *message = TS("TR_Setting_Switch_Card_Step_One_Hint");
    message = [message stringByAppendingFormat:@"\n%@",TS("TR_Setting_Switch_Card_Step_Two_Hint")];
    UIAlertController *alertVC = [UIAlertController alertControllerWithTitle:TS("tips") message:message preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *actionCancel = [UIAlertAction actionWithTitle:TS("Cancel") style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
    }];
    UIAlertAction *actionOK = [UIAlertAction actionWithTitle:TS("OK") style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        [weakSelf continueSwitchingCardWithIndex:index];
    }];
    [alertVC addAction:actionCancel];
    [alertVC addAction:actionOK];
    [self.navigationController presentModalViewController:alertVC animated:YES];
}

- (void)continueSwitchingCardWithIndex:(int)index {
    self.selectedCardIndex = index;
    [self getConfigSuccessRefreshIndex:NO animated:YES];
    
    [SVProgressHUD show];
    
    NSArray *iccids = [self.cellNetworkInfoManager listOfICCID];
    NSString *destIccid = @"";
    NSString *sourceIccid = @"";
    if (index == 0) {
        destIccid = [[iccids objectAtIndex:0] objectForKey:@"ICCID"];
        sourceIccid = [[iccids objectAtIndex:1] objectForKey:@"ICCID"];
    }else {
        destIccid = [[iccids objectAtIndex:1] objectForKey:@"ICCID"];
        sourceIccid = [[iccids objectAtIndex:0] objectForKey:@"ICCID"];
    }
    
    self.btnNavBack.enabled = NO;
    WeakSelf(weakSelf);
    [self.wakeUpManager requestWakeUpDevice:self.devID completed:^(int result) {
        if (result >= 0) {
            [weakSelf.cellNetworkInfoManager requestSwitchDestIccid:destIccid sourceIccid:sourceIccid deviceID:weakSelf.devID completed:^(int resultNetworkInfo) {
                if (resultNetworkInfo >= 0) {
                    [SVProgressHUD dismiss];
                    weakSelf.cardOne.switching = index == 0 ? YES : NO;
                    weakSelf.cardOne.hideSwitchButton = YES;
                    weakSelf.cardTwo.switching = index == 0 ? NO : YES;
                    weakSelf.cardTwo.hideSwitchButton = YES;
                    weakSelf.switchingSuccessTimeStamp = [[NSDate date] timeIntervalSince1970];
                    [weakSelf beginTryGetConfigDelay:10];
                }else {
                    weakSelf.cardOne.switching = NO;
                    weakSelf.cardTwo.switching = NO;
                    weakSelf.btnNavBack.enabled = YES;
                    [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"request error:%d",result]];
                }
                [weakSelf updateCardLabel];
            }];
        }else {
            weakSelf.cardOne.switching = NO;
            weakSelf.cardTwo.switching = NO;
            weakSelf.btnNavBack.enabled = YES;
            [weakSelf updateCardLabel];
            [SVProgressHUD showErrorWithStatus:[NSString stringWithFormat:@"唤醒失败 :%d",result]];
        }
    }];
}

- (void)beginTryGetConfigDelay:(int)delay {
    FUN_DevLogout(0, self.devID.UTF8String);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self tryGettingConfig];
    });
}

- (void)tryGettingConfig {
    WeakSelf(weakSelf);
    [self.wakeUpManager requestWakeUpDevice:self.devID completed:^(int result) {
        if (result >= 0) {
            [weakSelf.cellNetworkInfoManager request4GInfoWithDevice:weakSelf.devID timeOut:5000 completed:^(int resultNetworkInfo) {
                if (resultNetworkInfo >= 0) {
                    weakSelf.cardOne.switching = NO;
                    weakSelf.cardTwo.switching = NO;
                    weakSelf.btnNavBack.enabled = YES;
                    [weakSelf getConfigSuccessRefreshIndex:YES animated:NO];
                }else {
                    long long nowTimeStamp = [[NSDate date] timeIntervalSince1970];
                    if (nowTimeStamp - weakSelf.switchingSuccessTimeStamp > 120) {
                        weakSelf.cardOne.switching = NO;
                        weakSelf.cardTwo.switching = NO;
                        [weakSelf updateCardLabel];
                        weakSelf.btnNavBack.enabled = YES;
                        [SVProgressHUD showErrorWithStatus:TS("EE_DVR_SDK_TIMEOUT")];
                        
                    }else {
                        [weakSelf beginTryGetConfigDelay:1];
                    }
                }
            }];
        }else {
            long long nowTimeStamp = [[NSDate date] timeIntervalSince1970];
            if (nowTimeStamp - weakSelf.switchingSuccessTimeStamp > 60) {
                weakSelf.cardOne.switching = NO;
                weakSelf.cardTwo.switching = NO;
                [weakSelf updateCardLabel];
                weakSelf.btnNavBack.enabled = YES;
                [SVProgressHUD showErrorWithStatus:TS("EE_DVR_SDK_TIMEOUT")];
                
            }else {
                [weakSelf beginTryGetConfigDelay:1];
            }
        }
    }];
}

- (void)updateCardLabel {
    NSString *cardOneBase = [NSString stringWithFormat:@"%@%@1:",TS("TR_Setting_Card_Slot"), @" "];
    NSString *cardOneStatus = @"";
    UIColor *cardOneStatusColor = JFColor(@"#5A5A5A");
    self.cardOne.enableSwitch = YES;
    if (self.cardOne.switching || self.cardTwo.switching) {
        cardOneStatus = TS("TR_Setting_In_Transition");
    }else {
        if (self.cardOne.inUse) {
            cardOneStatus = TS("TR_Setting_In_Use");
        }else if (self.cardOne.illegalCard) {
            cardOneStatus = TS("TR_Setting_Incompatible");
            cardOneStatusColor = JFColor(@"#F05656");
            self.cardOne.enableSwitch = NO;
        }else if (self.cardOne.cardNumber.length <= 0 || [self.cardOne.cardNumber isEqualToString:@"nil"]) {
            cardOneStatus = TS("TR_Setting_Empty");
            cardOneStatusColor = JFColor(@"#F05656");
            self.cardOne.enableSwitch = NO;
        }else if (self.cardOne.cancelOut) {
            cardOneStatus = TS("TR_Logged_Out");
            cardOneStatusColor = JFColor(@"#F05656");
            self.cardOne.enableSwitch = NO;
        }else {
            cardOneStatus = TS("TR_Seting_Idle");
        }
    }
    cardOneStatus = [NSString stringWithFormat:@" %@",cardOneStatus];
    NSMutableAttributedString *attrStringOne = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@%@", cardOneBase, cardOneStatus]];
    // 设置左侧文字颜色
    [attrStringOne addAttribute:NSForegroundColorAttributeName value:JFColor(@"#5A5A5A") range:NSMakeRange(0, cardOneBase.length)];
    // 设置右侧文字颜色
    [attrStringOne addAttribute:NSForegroundColorAttributeName value:cardOneStatusColor range:NSMakeRange(cardOneBase.length, cardOneStatus.length)];
    self.lbCardSoltOne.attributedText = attrStringOne;
    
    NSString *cardTwoBase = [NSString stringWithFormat:@"%@%@2:",TS("TR_Setting_Card_Slot"),@" "];
    NSString *cardTwoStatus = @"";
    UIColor *cardTwoStatusColor = JFColor(@"#5A5A5A");
    self.cardTwo.enableSwitch = YES;
    if (self.cardOne.switching || self.cardTwo.switching) {
        cardTwoStatus = TS("TR_Setting_In_Transition");
    }else {
        if (self.cardTwo.inUse) {
            cardTwoStatus = TS("TR_Setting_In_Use");
        }else if (self.cardTwo.illegalCard) {
            cardTwoStatus = TS("TR_Setting_Incompatible");
            cardTwoStatusColor = JFColor(@"#F05656");
            self.cardTwo.enableSwitch = NO;
        }else if (self.cardTwo.cardNumber.length <= 0 || [self.cardTwo.cardNumber isEqualToString:@"nil"]) {
            cardTwoStatus = TS("TR_Setting_Empty");
            cardTwoStatusColor = JFColor(@"#F05656");
            self.cardTwo.enableSwitch = NO;
        }else if (self.cardTwo.cancelOut) {
            cardTwoStatus = TS("TR_Logged_Out");
            cardTwoStatusColor = JFColor(@"#F05656");
            self.cardTwo.enableSwitch = NO;
        }else {
            cardTwoStatus = TS("TR_Seting_Idle");
        }
    }
    cardTwoStatus = [NSString stringWithFormat:@" %@",cardTwoStatus];
    NSMutableAttributedString *attrStringTwo = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@%@", cardTwoBase, cardTwoStatus]];
    // 设置左侧文字颜色
    [attrStringTwo addAttribute:NSForegroundColorAttributeName value:JFColor(@"#5A5A5A") range:NSMakeRange(0, cardTwoBase.length)];
    // 设置右侧文字颜色
    [attrStringTwo addAttribute:NSForegroundColorAttributeName value:cardTwoStatusColor range:NSMakeRange(cardTwoBase.length, cardTwoStatus.length)];
    self.lbCardSoltTwo.attributedText = attrStringTwo;
}

//MARK: EventAction
//MARK: 点击返回
- (void)btnBackClicked{
    [self.navigationController popViewControllerAnimated:YES];
}

//MARK: - LazyLoad
- (UILabel *)lbCardSoltOne {
    if (!_lbCardSoltOne) {
        _lbCardSoltOne = [[UILabel alloc] init];
        _lbCardSoltOne.font = JFFont(15);
        _lbCardSoltOne.textColor = JFColor(@"#5A5A5A");
        _lbCardSoltOne.textAlignment = NSTextAlignmentLeft;
        _lbCardSoltOne.adjustsFontSizeToFitWidth = YES;
        _lbCardSoltOne.text = [NSString stringWithFormat:@"%@%@1:",TS("TR_Setting_Card_Slot"), @" "];
    }
    
    return _lbCardSoltOne;
}

- (CellNetworkCard *)cardOne {
    if (!_cardOne) {
        _cardOne = [[CellNetworkCard alloc] init];
        _cardOne.layer.cornerRadius = 10;
        _cardOne.layer.masksToBounds = YES;
        WeakSelf(weakSelf);
        _cardOne.CellNetworkCardSwitchIndex = ^(int index) {
            [weakSelf switchingCardWithIndex:index];
        };
    }
    
    return _cardOne;
}

- (UILabel *)lbCardSoltTwo {
    if (!_lbCardSoltTwo) {
        _lbCardSoltTwo = [[UILabel alloc] init];
        _lbCardSoltTwo.font = JFFont(15);
        _lbCardSoltTwo.textColor = JFColor(@"#5A5A5A");
        _lbCardSoltTwo.textAlignment = NSTextAlignmentLeft;
        _lbCardSoltTwo.adjustsFontSizeToFitWidth = YES;

        _lbCardSoltTwo.text = [NSString stringWithFormat:@"%@%@2:",TS("TR_Setting_Card_Slot"), @" "];
    }
    
    return _lbCardSoltTwo;
}

- (CellNetworkCard *)cardTwo {
    if (!_cardTwo) {
        _cardTwo = [[CellNetworkCard alloc] init];
        _cardTwo.layer.cornerRadius = 10;
        _cardTwo.layer.masksToBounds = YES;
        WeakSelf(weakSelf);
        _cardTwo.CellNetworkCardSwitchIndex = ^(int index) {
            [weakSelf switchingCardWithIndex:index];
        };
    }
    
    return _cardTwo;
}

- (JFWakeUpManager *)wakeUpManager {
    if (!_wakeUpManager) {
        _wakeUpManager = [[JFWakeUpManager alloc] init];
    }
    
    return _wakeUpManager;
}

- (CellNetworkInfoManager *)cellNetworkInfoManager {
    if (!_cellNetworkInfoManager) {
        _cellNetworkInfoManager = [[CellNetworkInfoManager alloc] init];
    }
    
    return _cellNetworkInfoManager;
}

- (UILabel *)lbHint {
    if (!_lbHint) {
        _lbHint = [[UILabel alloc] init];
        _lbHint.numberOfLines = 0;
        _lbHint.textAlignment = NSTextAlignmentLeft;
        _lbHint.font = JFFont(13);
        _lbHint.textColor = JFColor(@"#8F8F8F");
        _lbHint.text = TS("TR_Setting_Network_Card_Change_Hint");
    }
    
    return _lbHint;
}

@end
