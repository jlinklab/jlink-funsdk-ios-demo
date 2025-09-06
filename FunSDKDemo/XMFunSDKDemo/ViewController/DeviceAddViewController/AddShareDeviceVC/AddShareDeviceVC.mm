//
//  SerialNumAddViewController.m
//  FunSDKDemo
//
//  Created by wujiangbo on 2018/11/12.
//  Copyright © 2018年 wujiangbo. All rights reserved.
//

#import "AddShareDeviceVC.h"
#import "AddDeviceInputCell.h"
#import <Masonry/Masonry.h>
#import "DeviceManager.h"
#import "MyStringManager.h"
#import "ItemViewController.h"
#import "ScanViewController.h"
#import <FunSDK/FunSDK2.h>
#import "DeviceShareManager.h"

@interface AddShareDeviceVC ()<UITableViewDelegate,UITableViewDataSource,DeviceManagerDelegate>
{
    NSArray *titleArray;                //列表数组
    DeviceManager *deviceManager;       //设备管理器
    UITextField *devNameTF;             //设备名
    UITextField *loginNameTF;           //登录名
    UITextField *devPswTF;              //设备密码
    UITextField *devSerialTF;           //设备序列号
    UITextField *devTypeTF;           //设备类型
    
    DeviceShareManager *shareManager;
    NSString *userID;
    NSString *permissions;
}
@property (nonatomic,strong)UITableView *listTableView;         //输入列表
@property (nonatomic,strong)UIButton *addBtn;                   //添加按钮
@property (nonatomic, assign) time_t time;
@property (nonatomic, copy) NSString *devPID; // 设备PID: 读取途径 1.设备二维码携带
@property (nonatomic, assign) int devType;
@property (nonatomic,assign) BOOL needDealScanCode;
@property (nonatomic,copy) NSString *lastScanCode;

@end

@implementation AddShareDeviceVC

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.devType = 0;
    self.devPID = @"";
    
    self.view.backgroundColor = [UIColor whiteColor];
    //设备管理器
    deviceManager = [[DeviceManager alloc] init];
    deviceManager.delegate = self;
    //设置导航栏
    [self setNaviStyle];
    //初始化数据
    [self initDataSource];
    [self.view addSubview:self.listTableView];
    [self.view addSubview:self.addBtn];
    
    //控件布局
    [self configSubView];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
}

- (void)setNaviStyle {
    self.navigationItem.title = TS("TR_Title_Add_Dev_By_qrShared");
    self.navigationItem.titleView = [[UILabel alloc] initWithTitle:self.navigationItem.title name:NSStringFromClass([self class])];
    
    UIBarButtonItem *leftBtn = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"new_back.png"] style:UIBarButtonItemStylePlain target:self action:@selector(popViewController)];
    self.navigationItem.leftBarButtonItem = leftBtn;
}

#pragma mark - 控件布局
-(void)configSubView{
    [self.listTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(@120);
        make.width.equalTo(self.view.mas_width).multipliedBy(0.9);
        make.height.equalTo(@250);
        make.centerX.equalTo(self.view.mas_centerX);
    }];
    
    [self.addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.listTableView.mas_bottom).offset(40);
        make.width.equalTo(self.view.mas_width).multipliedBy(0.9);
        make.height.equalTo(@45);
        make.centerX.equalTo(self.view);
    }];
}

#pragma mark - button event
-(void)popViewController{
    if([SVProgressHUD isVisible]){
        [SVProgressHUD dismiss];
    }
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark 点击空白处关闭键盘
-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

#pragma mark 扫描到分享二维码信息后，添加设备
-(void)addBtnClicked{
    [SVProgressHUD show];
    if (!shareManager) {
        shareManager = [[DeviceShareManager alloc] init];
    }
    __weak typeof(self) blockSelf = self;
    [shareManager addSharedDevice:devSerialTF.text shareAccountID:userID permission:permissions completion:^(int result){
        if (result >= 0) {
            //扫码添加分享设备成功
            [blockSelf addDeviceToSDKCatch];
            [SVProgressHUD dismissWithSuccess:@"Success"];
        }else{
            if (result == -4124) {
                //已被取消分享
                [SVProgressHUD dismissWithError:@"Sharing has been canceled"];
            }else if (result == -4101){
                //不能分享给自己
                [SVProgressHUD dismissWithError:@"Cannot share with oneself"];
            }else{
                [MessageUI ShowErrorInt:result];
            }
        }
    }];
}

- (void)addDeviceToSDKCatch {
    //把设备用户名密码同步给SDK，后续连接设备时SDK会直接使用这些信息
    FUN_DevSetLocalPwd(CSTR(devSerialTF.text), CSTR(loginNameTF.text), CSTR(devPswTF.text));
    
    DeviceObject *device = [[DeviceObject alloc] init];
    device.deviceMac = devSerialTF.text;
    device.nType = self.devType;
    device.deviceName = devSerialTF.text;
    device.loginName = loginNameTF.text;
    device.loginPsw = devPswTF.text;
    //直接添加到设备数组中。也可以重新调用接口请求分享给自己的所有设备
    [[DeviceControl getInstance] addDevice:device];
    
    SDBDeviceInfo devInfo = {0};
    strncpy(devInfo.Devmac, CSTR(device.deviceMac), 64);
    strncpy(devInfo.Devname, CSTR(device.deviceName), 128);
    strncpy(devInfo.loginName, CSTR(device.loginName), 16);
    strncpy(devInfo.loginPsw, CSTR(devPswTF.text), 64);
    devInfo.nType = device.nType;
    #pragma mark 绑定设备信息到开发账户下
    int result = Fun_AddDevInfoToDataCenterAsync(FUN_RegWnd((__bridge LP_WND_OBJ)self), &devInfo, 0, 0, "",10000,0);
    if (result < 0) {
        [MessageUI ShowError:TS("EE_AS_SYS_GET_USER_INFO_CODE1")];
        return;
    }
}
#pragma mark 点击二维码扫描
-(void)selectBtnBtnClick:(UIButton*)sender{
    ScanViewController *VC = [[ScanViewController alloc] init];
    __weak typeof(self) blockSelf = self;
    VC.block = ^(NSString *text){
        [blockSelf decodeQRString:text];
    };
    
    [self.navigationController pushViewController:VC animated:YES];
}

- (void)decodeQRString:(NSString*)qrString {
    int deviceType = -1;
    NSString *devMac = @"";
    NSString *devUserName = @"";
    NSString *devUserPwd = @"";
    NSDictionary *dicInfo = [self decodeShareInfo:qrString];
    permissions = [dicInfo objectForKey:@"permissions"];
    devMac = [[dicInfo objectForKey:@"devId"] lowercaseString];
    if ([dicInfo objectForKey:@"pwd"]) {
        devUserPwd = [dicInfo objectForKey:@"pwd"];
    }
    if ([dicInfo objectForKey:@"loginName"]) {
        devUserName = [dicInfo objectForKey:@"loginName"];
    }
    self.devType = [[dicInfo objectForKey:@"devType"] intValue];
    userID = [dicInfo objectForKey:@"userId"];
    
    int expiredTime = [[dicInfo objectForKey:@"shareTimes"] intValue];
    time_t now = time(NULL);
    double diff = difftime(now, expiredTime);
    if (diff > 1800000 && expiredTime != 0) {
        //二维码已过期，过期时间限制可以自行设置
        [SVProgressHUD showErrorWithStatus:TS("TR_QRCode_Is_Expired")];
        return;
    }
    devNameTF.text = devMac;
    devSerialTF.text = devMac;
    loginNameTF.text = devUserName;
    devPswTF.text = devUserPwd;
    devTypeTF.text = [NSString stringWithFormat:@"%d",self.devType];
    
}

//MARK: - 解析分享内容
-(NSMutableDictionary *)decodeShareInfo:(NSString *)info{
    NSMutableDictionary *dicInfo;
    NSRange range = [info rangeOfString:@"shareInfo="];
    if (range.location != NSNotFound) {
        info = [info substringFromIndex:(range.location + @"shareInfo=".length)];
        
        char decode[1024] = {0};
        FUN_DecGeneralDevInfo([info UTF8String], decode);
        
        
        NSData *jsonData = [[NSString stringWithUTF8String:decode] dataUsingEncoding:NSUTF8StringEncoding];
        NSError *err;
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData
                                                            options:NSJSONReadingMutableContainers
                                                              error:&err];
        if (dic) {
            dicInfo = [dic mutableCopy];
        }
        
    }
    
    
    return dicInfo;
}

#pragma mark - tableViewDataSource/Delegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return titleArray.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    AddDeviceInputCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AddDeviceInputCell"];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSString *titleStr = titleArray[indexPath.row];
    
    cell.customTitle.text = titleStr;
    
    if ([titleStr isEqualToString:TS("Device_Name")]) {
        cell.inputTextField.attributedPlaceholder =
        [[NSAttributedString alloc]initWithString:TS("Enter_Device_Name") attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12]}];
        devNameTF = cell.inputTextField;
    }
    else if ([titleStr isEqualToString:TS("serial_number")]){
        cell.inputTextField.attributedPlaceholder =
        [[NSAttributedString alloc]initWithString:TS("Enter_serial_number") attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12]}];
        devSerialTF = cell.inputTextField;
        //添加扫描二维码按钮
        if (!cell.selectBtn) {
            cell.selectBtn = [[UIButton alloc] initWithFrame:CGRectMake(ScreenWidth* 0.9 - 40, 10, 30, 30)];
            [cell.selectBtn setImage:[UIImage imageNamed:@"QRCode.png"] forState:UIControlStateNormal];
            [cell.selectBtn addTarget:self action:@selector(selectBtnBtnClick:) forControlEvents:UIControlEventTouchUpInside];
            cell.selectBtn.tag = 9;
            [cell addSubview:cell.selectBtn];
        }
    }
    else if ([titleStr isEqualToString:TS("UserName")]){
        cell.inputTextField.attributedPlaceholder =
        [[NSAttributedString alloc]initWithString:TS("Enter_LoginName") attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12]}];
        cell.inputTextField.text = @"";
        cell.inputTextField.enabled = NO;
        loginNameTF = cell.inputTextField;
    }
    else if ([titleStr isEqualToString:TS("Password2")]){
        cell.inputTextField.attributedPlaceholder =
        [[NSAttributedString alloc]initWithString:TS("Enter_LoginPassword") attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12]}];
        devPswTF = cell.inputTextField;
    }
    else if ([titleStr isEqualToString:TS("device_type")]){
        cell.inputTextField.attributedPlaceholder =
        [[NSAttributedString alloc]initWithString:TS("Slect_Device_Type") attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12]}];
        devTypeTF = cell.inputTextField;
        //添加选择设备类型按钮
        if (!cell.selectBtn) {
            cell.selectBtn = [[UIButton alloc] initWithFrame:CGRectMake(ScreenWidth* 0.9 - 40, 10, 30, 30)];
            [cell.selectBtn setImage:[UIImage imageNamed:[NSString getDeviceImageType:0]] forState:UIControlStateNormal];
            [cell.selectBtn addTarget:self action:@selector(selectBtnBtnClick:) forControlEvents:UIControlEventTouchUpInside];
            cell.selectBtn.tag = 10;
            [cell addSubview:cell.selectBtn];
        }
    }
    
    return cell;
}

#pragma mark - 回调 OnFunSDKResult
- (void)OnFunSDKResult:(NSNumber *) pParam {
    NSInteger nAddr = [pParam integerValue];
    MsgContent *msg = (MsgContent *)nAddr;
    switch (msg->id) {
        #pragma mark 绑定设备信息到开发账户回调
        case EMSG_SYS_ADD_DEV_INFO_BIND_TO_DEVELOP_ACCOUNT: {
            if (msg->param1 < 0) {
                [MessageUI ShowErrorInt:msg->param1];
                //如果失败，需要重试一次
            }else{
                //绑定设备信息到开发账号下成功，设备可以正常使用了
            }
        }
            break;
        default:
            break;
    }
}
#pragma mark - 界面和数据初始化
- (void)initDataSource {
    titleArray = @[TS("Device_Name"),TS("serial_number"),TS("UserName"),TS("Password2"),TS("device_type")];
}

-(UITableView *)listTableView{
    if (!_listTableView) {
        _listTableView = [[UITableView alloc] init];
        _listTableView.delegate = self;
        _listTableView.dataSource = self;
        _listTableView.scrollEnabled = NO;
        [_listTableView registerClass:[AddDeviceInputCell class] forCellReuseIdentifier:@"AddDeviceInputCell"];
    }
    
    return _listTableView;
}

-(UIButton *)addBtn{
    if (!_addBtn) {
        _addBtn = [[UIButton alloc] init];
        [_addBtn addTarget:self action:@selector(addBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [_addBtn setTitle:TS("OK") forState:UIControlStateNormal];
        [_addBtn setBackgroundColor:GlobalMainColor];
    }
    
    return _addBtn;
}

@end
