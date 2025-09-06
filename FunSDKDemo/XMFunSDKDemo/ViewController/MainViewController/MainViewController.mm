//
//  MainViewController.m
//  FunSDKDemo
//
//  Created by XM on 2018/5/16.
//  Copyright © 2018年 XM. All rights reserved.
//

#import "MainViewController.h"
#import "DeviceListViewController.h"
#import "AccountViewController.h"
#import "DeviceAddViewController.h"
#import "PhotosViewController.h"
#import "AboutDemoViewController.h"
#import "UserAccountModel.h"
#import "APLoginConfigVC.h"
#import "NewFeedBackViewController.h"
#import "LoginViewController.h"
#import "CZUnReadMsgService.h"
#import "CZCommunityController.h"

@interface MainViewController ()<UITableViewDelegate,UITableViewDataSource>
{
    UserAccountModel *accountModel;
    NSMutableArray *titleArray;
}
//登录状态按钮,如果未登录点击进入登录界面
@property (nonatomic, strong) UIBarButtonItem *loginBtn;
@property (nonatomic, strong) UITableView *mainTableView;

@end

@implementation MainViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    //设置导航栏样式
    [self setNaviStyle];
    [self initData];
    //判断用户登录类型,如果非自动登录需要跳转到登录界面
    //if ([LoginShowControl getAutoLoginType] == NO) {
        [self presentToLoginVC];
    //}
    //配置子试图
    [self configSubView];
}



- (void)setNaviStyle {
    self.navigationItem.title = TS("FunSDKDemo");
    self.navigationItem.titleView = [[UILabel alloc] initWithTitle:self.navigationItem.title name:NSStringFromClass([self class])];
    [self.navigationController.navigationBar setBarTintColor:GlobalMainColor];
    self.loginBtn = [[UIBarButtonItem alloc] initWithTitle:TS("Logout") style:UIBarButtonItemStyleDone target:self action:@selector(loginOpration)];
    self.navigationItem.rightBarButtonItem = self.loginBtn;
    self.loginBtn.tintColor = [UIColor whiteColor];
    self.navigationController.navigationBar.tintColor = [UIColor whiteColor];
}
- (void)initData {
    accountModel = [[UserAccountModel alloc] init];
    titleArray = (NSMutableArray*)@[TS("About_User"),TS("About_Device"),TS("DeviceList"),
                                    TS("photos"),TS("About_Demo"),TS("Online_Service"),TS("Community")];
}
- (void)configSubView {
    [self.view addSubview:self.mainTableView];
}

#pragma mark -- UITableViewDelegate/dataSource
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return titleArray.count;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 15;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"mainCell"];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.textLabel.text = [titleArray objectAtIndex:indexPath.section];
    
    if ([cell.textLabel.text containsString:TS("Online_Service")]) {
        //获取客服模块未读消息数
        [CZUnReadMsgService queryUnreadMsgWithDeviceData:[self getAllDevOemids] completion:^(NSNumber *count, NSError *error) {
            //拿到未读消息数量后，根据实际情况显示
            NSLog(@"queryUnreadMsgCount : %d",count);
            if(count.intValue > 0){
                cell.textLabel.text = [NSString stringWithFormat:@"%@  (%d%@)",TS("Online_Service"),count.intValue,TS("Unread_Massage")];
            }else{
                cell.textLabel.text = TS("Online_Service");
            }

        }];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *title = [titleArray objectAtIndex:indexPath.section];
    if ([title isEqualToString:TS("About_User")]) {
        //用户信息视图控制器，包括注册，登录，找回密码，修改密码等等
        if([[LoginShowControl getInstance] getLoginType] == loginTypeNone){
            [SVProgressHUD showErrorWithStatus: @"未登录"];
            return;
        }
        AccountViewController *accountVC = [[AccountViewController alloc] initWithNibName:nil bundle:nil];
        [self.navigationController pushViewController:accountVC animated:YES];
    }
    if ([title isEqualToString:TS("About_Device")]) {
        //如果是直连状态，不支持添加设备
        if ([[LoginShowControl getInstance] getLoginType] == loginTypeAP) {
            APLoginConfigVC *vc = [[APLoginConfigVC alloc] init];
            
            [self.navigationController pushViewController:vc animated:YES];
            return;
        }
        //添加设备控制器，包括序列号添加设备、IP域名添加设备、Wi-Fi快速配置添加设备、局域网搜索添加设备等
        DeviceAddViewController *deviceAddVC = [[DeviceAddViewController alloc] initWithNibName:nil bundle:nil];
        [self.navigationController pushViewController:deviceAddVC animated:YES];
    }
    if ([title isEqualToString:TS("DeviceList")]) {
        //设备列表控制器
        DeviceListViewController *devicelistVC = [[DeviceListViewController alloc] initWithNibName:nil bundle:nil];
        [self.navigationController pushViewController:devicelistVC animated:YES];
    }
    if ([title isEqualToString:TS("photos")]) {
        //本地相册控制器
        PhotosViewController *photosVC = [[PhotosViewController alloc] initWithNibName:nil bundle:nil];
        [self.navigationController pushViewController:photosVC animated:YES];
    }
    if ([title isEqualToString:TS("About_Demo")]) {
        //关于demo
        AboutDemoViewController *aboutDemoVC = [[AboutDemoViewController alloc] init];
        [self.navigationController pushViewController:aboutDemoVC animated:YES];
    }
    if ([title isEqualToString:TS("Online_Service")]) {
        //在线客服
        NewFeedBackViewController *newFeedBackViewController = [[NewFeedBackViewController alloc] init];
        [self.navigationController pushViewController:newFeedBackViewController animated:YES];
    }else if ([title isEqualToString:TS("Community")]) {
        //社区
        CZCommunityController *communityController = [[CZCommunityController alloc] init];
        [self.navigationController pushViewController:communityController animated:YES];
    }
    
}


- (NSMutableArray *)getAllDevOemids{
    NSMutableArray *deviceListArray = [[[DeviceControl getInstance] currentDeviceArray] mutableCopy];
    NSMutableArray *devOemidList = [[NSMutableArray alloc] initWithCapacity:0];
    for (int i = 0; i < deviceListArray.count; i++) {
        NSMutableDictionary *devDic = [[NSMutableDictionary alloc] initWithCapacity:0];
        DeviceObject *device = deviceListArray[i];
//传入设备的oemid、bossOemId
//        devDic[@"bossOemId"] = device.bossOemId;
//        devDic[@"oemid"] = device.oemid;
//        devDic[@"devId"] = device.devId;
        [devOemidList addObject:devDic];
    }
    return devOemidList;
}



#pragma mark -- 未登录或者登出按钮点击
- (void)loginOpration {
    //跳转到登陆界面
    //Jump to the login interface
    if ([[LoginShowControl getInstance] getLoginType] != loginTypeNone) {
        [accountModel loginOut];
        [[LoginShowControl getInstance] setLoginType:loginTypeNone];
    }
    [self presentToLoginVC];
}

- (void)presentToLoginVC {
    LoginViewController *loginV = [[LoginViewController alloc] initWithNibName:@"LoginViewController" bundle:nil];
       [self.navigationController pushViewController:loginV animated:YES];
}

- (UITableView *)mainTableView {
    if (!_mainTableView) {
        _mainTableView = [[UITableView alloc] initWithFrame:CGRectMake(10, 0, ScreenWidth - 20, ScreenHeight) style:UITableViewStylePlain];
        _mainTableView.delegate = self;
        _mainTableView.dataSource = self;
        _mainTableView.estimatedRowHeight = 0;
        _mainTableView.estimatedSectionHeaderHeight = 0;
        _mainTableView.estimatedSectionFooterHeight = 0;
        [_mainTableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"mainCell"];
        _mainTableView.tableFooterView = [UIView new];
    }
    return _mainTableView;
}
@end
