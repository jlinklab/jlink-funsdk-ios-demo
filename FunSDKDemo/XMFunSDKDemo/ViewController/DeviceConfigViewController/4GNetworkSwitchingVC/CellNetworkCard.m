//
//  CellNetworkCard.m
//   iCSee
//
//  Created by liuzhangyong on 2025/12/11.
//  Copyright © 2025 xiongmaitech. All rights reserved.
//

#import "CellNetworkCard.h"
#import "XMResizeButton.h"

@interface CellNetworkCard ()


// 运营商图标
@property (nonatomic, strong) UIImageView *imageViewOperator;
// 运营商名称
@property (nonatomic, strong) UILabel *lbName;
// 卡号
@property (nonatomic, strong) UILabel *lbCardNumber;
// 卡号复制按钮
@property (nonatomic, strong) XMResizeButton *btnCopyCardNumber;
// IMEI标签
@property (nonatomic, strong) UILabel *lbIMEIHeader;
// IMEI
@property (nonatomic, strong) UILabel *lbIMEI;
// IMEI复制按钮
@property (nonatomic, strong) XMResizeButton *btnCopyIMEI;
// 选中标志
@property (nonatomic, strong) UIImageView *imageViewSelected;
// 切换按钮
@property (nonatomic, strong) XMResizeButton *btnSwitching;

@end
@implementation CellNetworkCard

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.enableSwitch = YES;
        self.signalLevel = -1;
        // 左右边距
        CGFloat offsetLR = 20;
        // 上下边距
        CGFloat offsetTB = 16;

        
        [self addSubview:self.imageViewOperator];
        [self.imageViewOperator mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self).mas_offset(offsetLR);
            make.top.equalTo(self).mas_offset(offsetTB);
            make.width.equalTo(@40);
            make.height.equalTo(@40);
        }];
        
        [self addSubview:self.lbName];
        [self.lbName mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.imageViewOperator.mas_right).mas_offset(15);
            make.centerY.equalTo(self.imageViewOperator);
            make.height.equalTo(@21);
        }];
        
        [self addSubview:self.lbCardNumber];
        [self.lbCardNumber mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.imageViewOperator.mas_bottom).mas_offset(15);
            make.left.equalTo(self).mas_offset(offsetLR);
            make.height.equalTo(@29.5);
        }];
        
        [self addSubview:self.btnCopyCardNumber];
        [self.btnCopyCardNumber mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@30);
            make.height.equalTo(@30);
            make.left.equalTo(self.lbCardNumber.mas_right).mas_offset(2);
            make.centerY.equalTo(self.lbCardNumber);
        }];
        
        [self addSubview:self.lbIMEIHeader];
        [self.lbIMEIHeader mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self).mas_offset(offsetLR);
            make.top.equalTo(self.lbCardNumber.mas_bottom).mas_offset(20);
            make.height.equalTo(@15);
        }];
        
        [self addSubview:self.lbIMEI];
        [self.lbIMEI mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self).mas_offset(offsetLR);
            make.top.equalTo(self.lbIMEIHeader.mas_bottom).mas_offset(5);
            make.height.equalTo(@21);
        }];
        
        [self addSubview:self.btnCopyIMEI];
        [self.btnCopyIMEI mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@30);
            make.height.equalTo(@30);
            make.left.equalTo(self.lbIMEI.mas_right).mas_offset(2);
            make.centerY.equalTo(self.lbIMEI);
        }];
        
        [self addSubview:self.imageViewSelected];
        [self.imageViewSelected mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@38);
            make.height.equalTo(@38);
            make.right.equalTo(self);
            make.bottom.equalTo(self);
        }];
        
        CGFloat textWidth = [UIServiceManager getTextWidthFromContent:TS("TR_Setting_Switch") maxHeight:20 font:JFFont(14)];
        [self addSubview:self.btnSwitching];
        [self.btnSwitching mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self).mas_offset(-11);
            make.centerY.equalTo(self.lbIMEI);
            make.height.equalTo(@27.5);
            make.width.mas_equalTo(13 + 15 + 2.5 + textWidth + 13);
        }];
        
        [self addSubview:self.btnSignalLevel];
        [self.btnSignalLevel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@36);
            make.height.equalTo(@21);
            make.top.equalTo(self).mas_offset(22);
            make.right.equalTo(self).mas_offset(-15);
        }];
        
        
        [self addSubview:self.containerEmptyCard];
        [self.containerEmptyCard mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    
    return self;
}

- (void)setCardType:(CellNetworkCardType)cardType {
    _cardType = cardType;
    
    [self updateCard];
}

- (void)setInUse:(BOOL)inUse {
    _inUse = inUse;
    [self updateCard];
}

- (void)setCardNumber:(NSString *)cardNumber {
    if (cardNumber.length <= 0) {
        cardNumber = @"nil";
    }
    _cardNumber = cardNumber;
    
    if (cardNumber.length <= 4) {
        self.containerEmptyCard.hidden = NO;
    }else {
        self.containerEmptyCard.hidden = YES;
    }
    
    self.lbCardNumber.text = [self formatICCIDOrIMEI:cardNumber];
}

- (void)setIMEI:(NSString *)IMEI {
    _IMEI = IMEI;
    
    self.lbIMEI.text = [self formatICCIDOrIMEI:IMEI];
}

- (void)setSignalLevel:(int)signalLevel {
    _signalLevel = signalLevel;
    
    if (signalLevel >= 0) {
        [self.btnSignalLevel setImage:[self getSignalImageLevel:signalLevel] forState:UIControlStateNormal];
        self.btnSignalLevel.hidden = !self.inUse;
    }
}

- (NSString *)formatICCIDOrIMEI:(NSString *)iccid {
    // 确保输入的 iccid 非空且长度至少为 4
    if (iccid == nil || iccid.length < 4) {
        return iccid;
    }
    
    NSMutableString *formattedICCID = [NSMutableString string];
    
    // 每隔 4 个字符添加一个空格
    for (NSInteger i = 0; i < iccid.length; i += 4) {
        // 取出每 4 个字符
        NSRange range = NSMakeRange(i, MIN(4, iccid.length - i));
        NSString *substring = [iccid substringWithRange:range];
        [formattedICCID appendString:substring];
        
        // 如果不是最后一组，添加空格
        if (i + 4 < iccid.length) {
            [formattedICCID appendString:@" "];
        }
    }
    
    return formattedICCID;
}

- (void)updateCard {
    self.backgroundColor = self.inUse? UIColor.greenColor : UIColor.grayColor;
    self.btnSignalLevel.hidden = (self.inUse && self.signalLevel >= 0) ? NO : YES;
    self.lbIMEIHeader.text = @"IMEI";
    // 设置按钮显示隐藏
    self.btnSwitching.hidden = self.hideSwitchButton;
    self.imageViewSelected.hidden = !self.inUse;
    // 设置文字颜色
    self.lbName.textColor = JFColor(self.inUse ? @"#000000" : @"#9D9CA0");
    self.lbCardNumber.textColor = JFColor(self.inUse ? @"#000000" : @"#9D9CA0");
    self.lbIMEIHeader.textColor = JFColor(self.inUse ? @"#000000" : @"#9D9CA0");
    self.lbIMEI.textColor = JFColor(self.inUse ? @"#000000" : @"#9D9CA0");
    // 设置按钮
    [self.btnCopyCardNumber setImage:[[UIImage imageNamed:self.inUse ? @"ic_copy" : @"ic_copy_no"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    [self.btnCopyIMEI setImage:[[UIImage imageNamed:self.inUse ? @"ic_copy" : @"ic_copy_no"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
    
    switch (self.cardType) {
        case CellNetworkCardType_China_Telecom:
        {
            // 设置图标
            self.imageViewOperator.image = [UIImage imageNamed:self.inUse ? @"ic_telecom" : @"ic_telecom_no"];
            // 设置文字
            self.lbName.text = TS("TR_Setting_China_Telecom");
        }
            break;
        case CellNetworkCardType_China_Mobile:
        {
            // 设置图标
            self.imageViewOperator.image = [UIImage imageNamed:self.inUse ? @"ic_mobile" : @"ic_mobile_no"];
            // 设置文字
            self.lbName.text = TS("TR_Setting_China_Mobile");
        }
            break;
        case CellNetworkCardType_China_Unicom:
        {
            // 设置图标
            self.imageViewOperator.image = [UIImage imageNamed:self.inUse ? @"ic_unicom" : @"ic_unicom_no"];
            // 设置文字
            self.lbName.text = TS("TR_Setting_China_Unicom");
        }
            break;
        default:
            break;
    }
}

- (void)setSwitching:(BOOL)switching {
    _switching = switching;

//    // 新的图标+文字提示
//    if (switching) {
//        self.btnSignalLevel.hidden = YES;
//        self.switchingContainer.hidden = NO;
//        //[self.signalAnimationView displayJsonFileWithPath:[[NSBundle mainBundle] pathForResource:@"signal" ofType:@"json"] speed:1];
//    }else {
//        self.switchingContainer.hidden = YES;
//        
//    }
}

- (void)setHideSwitchButton:(BOOL)hideSwitchButton {
    _hideSwitchButton = hideSwitchButton;

    if (self.enableSwitch) {
        self.btnSwitching.hidden = hideSwitchButton;
    }else {
        self.btnSwitching.hidden = YES;
    }
}

- (void)setEnableSwitch:(BOOL)enableSwitch {
    _enableSwitch = enableSwitch;
    
    self.hideSwitchButton = self.hideSwitchButton;
}

/** 通过卡号获取运营商信息*/
+ (CellNetworkCardType)getCarrierFromICCID:(NSString *)iccid {
    // 确保 ICCID 长度是 20 位且非空
    if (iccid == nil || iccid.length != 20) {
        return CellNetworkCardType_Unkown; // 无效 ICCID
    }
    
    // 获取前六位，判断运营商
    NSString *prefix = [iccid substringToIndex:6];
    
    if ([prefix isEqualToString:@"898600"] ||
        [prefix isEqualToString:@"898602"] ||
        [prefix isEqualToString:@"898604"] ||
        [prefix isEqualToString:@"898607"] ||
        [prefix isEqualToString:@"898608"]) {
        return CellNetworkCardType_China_Mobile; // 中国移动
    }
    
    if ([prefix isEqualToString:@"898601"] ||
        [prefix isEqualToString:@"898606"] ||
        [prefix isEqualToString:@"898609"]) {
        return CellNetworkCardType_China_Unicom; // 中国联通
    }
    
    if ([prefix isEqualToString:@"898603"] ||
        [prefix isEqualToString:@"898611"]) {
        return CellNetworkCardType_China_Telecom; // 中国电信
    }
    
    return CellNetworkCardType_Unkown; // 未知运营商
}

//MARK: - EventAction
- (void)btnCopyCardNumberClicked {
    [SVProgressHUD showSuccessWithStatus:TS("TR_Copy_Success")];
    [[UIPasteboard generalPasteboard] setString:self.cardNumber];
}

- (void)btnCopyIMEIClicked {
    [SVProgressHUD showSuccessWithStatus:TS("TR_Copy_Success")];
    [[UIPasteboard generalPasteboard] setString:self.IMEI];
}

- (void)btnSwitchingClicked {
    if (self.CellNetworkCardSwitchIndex) {
        self.CellNetworkCardSwitchIndex(self.index);
    }
}

// 通过信号强度获取对应图片
- (UIImage *)getSignalImageLevel:(int)level{
    if (level < 0) {
        return [UIImage imageNamed:@"4G_Signal_0"];
    }else if (level < 1){
        return [UIImage imageNamed:@"4G_Signal_1"];
    }else if (level < 2){
        return [UIImage imageNamed:@"4G_Signal_2"];
    }else if (level < 3){
        return [UIImage imageNamed:@"4G_Signal_3"];
    }else{
        return [UIImage imageNamed:@"4G_Signal_4"];
    }
}


- (UIImageView *)imageViewOperator {
    if (!_imageViewOperator) {
        _imageViewOperator = [[UIImageView alloc] init];
    }
    
    return _imageViewOperator;
}

- (UILabel *)lbName {
    if (!_lbName) {
        _lbName = [[UILabel alloc] init];
        _lbName.font = JFFont(15);
        _lbName.textAlignment = NSTextAlignmentLeft;
    }
    
    return _lbName;
}

- (UILabel *)lbCardNumber {
    if (!_lbCardNumber) {
        _lbCardNumber = [[UILabel alloc] init];
        _lbCardNumber.font = JFFontWeightAndSize(@"Semibold", 21);
        _lbCardNumber.textAlignment = NSTextAlignmentLeft;
        _lbCardNumber.numberOfLines = 1;
    }
    
    return _lbCardNumber;
}

- (XMResizeButton *)btnCopyCardNumber {
    if (!_btnCopyCardNumber) {
        _btnCopyCardNumber = [XMResizeButton resizeButtonWithSystemType:UIButtonTypeSystem];
        [_btnCopyCardNumber setImageWidth:20 height:20 offsetTop:5 offsetLeft:5];
        [_btnCopyCardNumber setImage:[UIImage imageNamed:@""] forState:UIControlStateNormal];
        [_btnCopyCardNumber addTarget:self action:@selector(btnCopyCardNumberClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    
    return _btnCopyCardNumber;
}

- (UILabel *)lbIMEIHeader {
    if (!_lbIMEIHeader) {
        _lbIMEIHeader = [[UILabel alloc] init];
        _lbIMEIHeader.font = JFFont(11);
        _lbIMEIHeader.textAlignment = NSTextAlignmentLeft;
        _lbIMEIHeader.numberOfLines = 1;
    }
    
    return _lbIMEIHeader;
}

- (UILabel *)lbIMEI {
    if (!_lbIMEI) {
        _lbIMEI = [[UILabel alloc] init];
        _lbIMEI.font = JFFont(15);
        _lbIMEI.textAlignment = NSTextAlignmentLeft;
        _lbIMEI.numberOfLines = 1;
    }
    
    return _lbIMEI;
}

- (XMResizeButton *)btnCopyIMEI {
    if (!_btnCopyIMEI) {
        _btnCopyIMEI = [XMResizeButton resizeButtonWithSystemType:UIButtonTypeSystem];
        [_btnCopyIMEI setImageWidth:20 height:20 offsetTop:5 offsetLeft:5];
        [_btnCopyIMEI setImage:[UIImage imageNamed:@""] forState:UIControlStateNormal];
        [_btnCopyIMEI addTarget:self action:@selector(btnCopyIMEIClicked) forControlEvents:UIControlEventTouchUpInside];
    }
    
    return _btnCopyIMEI;
}

- (UIImageView *)imageViewSelected {
    if (!_imageViewSelected) {
        _imageViewSelected = [[UIImageView alloc] init];
        _imageViewSelected.image = [UIImage imageNamed:@"img_select"];
        _imageViewSelected.hidden = YES;
    }
    
    return _imageViewSelected;
}

- (XMResizeButton *)btnSwitching {
    if (!_btnSwitching) {
        _btnSwitching = [XMResizeButton resizeButtonWithSystemType:UIButtonTypeSystem];
        [_btnSwitching setImageWidth:15 height:15 offsetTop:6.25 offsetLeft:13];
        CGFloat textWidth = [UIServiceManager getTextWidthFromContent:TS("TR_Setting_Switch") maxHeight:20 font:JFFont(14)];
        [_btnSwitching setTitleWidth:textWidth height:20 offsetTop:3.75 offsetLeft:13 + 15 + 2.5];
        _btnSwitching.titleLabel.font = JFFont(14);
        [_btnSwitching setTitle:TS("TR_Setting_Switch") forState:UIControlStateNormal];
        [_btnSwitching setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_btnSwitching setImage:[[UIImage imageNamed:@"ic_switch"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
        [_btnSwitching addTarget:self action:@selector(btnSwitchingClicked) forControlEvents:UIControlEventTouchUpInside];
        _btnSwitching.backgroundColor = UIColor.orangeColor;
        _btnSwitching.layer.cornerRadius = 27.5 / 2.0;
        _btnSwitching.layer.masksToBounds = YES;
        _btnSwitching.hidden = YES;
    }
    
    return _btnSwitching;
}

- (XMResizeButton *)btnSignalLevel {
    if (!_btnSignalLevel) {
        _btnSignalLevel = [XMResizeButton resizeButtonWithSystemType:UIButtonTypeCustom];
        [_btnSignalLevel setImageWidth:30 height:17 offsetTop:2 offsetLeft:3];
        _btnSignalLevel.hidden = YES;
        _btnSignalLevel.layer.cornerRadius = 10.5;
        _btnSignalLevel.layer.masksToBounds = YES;
        _btnSignalLevel.backgroundColor = [UIColor colorWithRed:255/255.0 green:255/255.0 blue:255/255.0 alpha:0.5];
    }
    
    return _btnSignalLevel;
}

- (UIView *)containerEmptyCard {
    if (!_containerEmptyCard) {
        _containerEmptyCard = [[UIView alloc] init];
        
        UIImageView *imageView = [[UIImageView alloc] init];
        imageView.image = [UIImage imageNamed:@"4g_network_img_bg"];
        [_containerEmptyCard addSubview:imageView];
        [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(_containerEmptyCard);
        }];
        
        UILabel *label = [[UILabel alloc] init];
        label.textAlignment = NSTextAlignmentCenter;
        label.font = JFFontWeightAndSize(@"Medium", 16);
        label.textColor = JFColor(@"#333333");
        label.text = TS("TR_Setting_No_Flow_Card_Inserted");
        label.numberOfLines = 0;
        CGFloat width = [UIServiceManager getTextWidthFromContent:TS("TR_Setting_No_Flow_Card_Inserted") maxHeight:30 font:JFFontWeightAndSize(@"Medium", 16)];
        CGFloat height = 30;
        if (width > SCREEN_WIDTH - 100) {
            width = SCREEN_WIDTH - 100;
            height = [UIServiceManager getTextHeightFromContent:TS("TR_Setting_No_Flow_Card_Inserted") maxWidth:width font:JFFontWeightAndSize(@"Medium", 16)];
        }
        
        [_containerEmptyCard addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(width);
            make.height.mas_equalTo(height);
            make.center.equalTo(_containerEmptyCard).mas_offset(12.5);
            make.centerY.equalTo(_containerEmptyCard);
        }];
        
        UIImageView *imageViewLeftIcon = [[UIImageView alloc] init];
        imageViewLeftIcon.image = [UIImage imageNamed:@"hint_empty_card"];
        [_containerEmptyCard addSubview:imageViewLeftIcon];
        [imageViewLeftIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(25);
            make.height.mas_equalTo(25);
            make.centerY.equalTo(_containerEmptyCard);
            make.right.equalTo(label.mas_left);
        }];
        
        _containerEmptyCard.hidden = YES;
    }
    
    return _containerEmptyCard;
}

- (void)dealloc {

}

@end
