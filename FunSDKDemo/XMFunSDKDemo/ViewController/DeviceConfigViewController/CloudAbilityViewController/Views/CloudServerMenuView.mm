//
//  CloudServerMenuView.m
//   FunSDKDemo
//
//  Created by kevin on 2022/11/28.
//  Copyright © 2022 xiongmaitech. All rights reserved.
//

#import "CloudServerMenuView.h"
#import "UIView+Layout.h"



@interface JFImageTitleCenterCell : UITableViewCell

@property (nonatomic,strong) UIImageView *leftIcon;
@property (nonatomic,strong) UILabel *lbTitle;

- (void)cellWihtIcon:(BOOL)containsIcon;

@end
@implementation JFImageTitleCenterCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.leftIcon = [[UIImageView alloc] init];
        self.lbTitle = [[UILabel alloc] init];
        self.lbTitle.textColor = UIColor.whiteColor;
        self.lbTitle.font = [UIFont systemFontOfSize:15];
        self.lbTitle.numberOfLines = 2;
        
        [self.contentView addSubview:self.leftIcon];
        [self.leftIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self).mas_offset(15);
            make.width.equalTo(@25);
            make.height.equalTo(@25);
            make.centerY.equalTo(self);
        }];
        [self.contentView addSubview:self.lbTitle];
        [self.lbTitle mas_makeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self.leftIcon.mas_trailing);
            make.top.equalTo(self);
            make.bottom.equalTo(self);
            make.trailing.equalTo(self);
        }];
    }
    
    return self;
}

- (void)cellWihtIcon:(BOOL)containsIcon{
    if (containsIcon) {
        self.lbTitle.textAlignment = NSTextAlignmentNatural;
        [self.leftIcon mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self).mas_offset(10);
            make.width.equalTo(@25);
            make.height.equalTo(@25);
            make.centerY.equalTo(self);
        }];
        [self.lbTitle mas_makeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self.leftIcon.mas_trailing).mas_offset(5);
            make.top.equalTo(self);
            make.bottom.equalTo(self);
            make.trailing.equalTo(self);
        }];
    }else{
        self.lbTitle.textAlignment = NSTextAlignmentCenter;
        [self.leftIcon mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self).mas_offset(0);
            make.width.equalTo(@0);
            make.height.equalTo(@0);
            make.centerY.equalTo(self);
        }];
        [self.lbTitle mas_makeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self.leftIcon.mas_trailing);
            make.top.equalTo(self);
            make.bottom.equalTo(self);
            make.trailing.equalTo(self);
        }];
    }
}

@end



@interface CloudServerMenuView ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) NSArray *titleArray;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) alertResult alertResult;
@property (nonatomic, strong) UIView *bgView;
@end
@implementation CloudServerMenuView
-(instancetype)initWithTitleArray:(NSArray *)array alertResult:(alertResult)alertResult {
    self = [super init];
    if (self) {
        self.frame = [UIScreen mainScreen].bounds;
        self.backgroundColor =[UIColor clearColor];
        self.titleArray = [[NSArray alloc] initWithArray:array];
        self.alertResult = alertResult;
        
        [self setupUI];
         
         
    }
    return self;
}

-(void)showAlertView:(UIView *)view  {
    UIWindow *keyWindow = [UIApplication sharedApplication].keyWindow;
    
    [keyWindow addSubview:self];
    
    [self creatShowAnimation];
}

-(void)setupUI{
    CGFloat maxWidth = 0;
    for (int i = 0; i < self.titleArray.count; i ++) {
        CGFloat textWidth = [self.titleArray[i][@"funName"] boundingRectWithSize:CGSizeMake(MAXFLOAT, 20) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14]} context:nil].size.width;
        if (textWidth > maxWidth) {
            maxWidth = textWidth;
        }
    }
    UIButton *btnBg = [[UIButton alloc] initWithFrame:self.frame];
    [btnBg addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btnBg];
    self.bgView = [[UIView alloc] init];
    self.bgView.backgroundColor = [UIColor colorWithHexStr:@"#000000"];
    [self.bgView.layer setMasksToBounds:YES];
    [self.bgView.layer setCornerRadius:8];
    [self addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(maxWidth + 56);
        make.top.mas_equalTo(NavHeight - 10);
        make.trailing.mas_equalTo(-15);
        make.height.mas_equalTo(38*self.titleArray.count);
    }];
    
    self.tableView = [[UITableView alloc] init];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.backgroundColor = UIColor.blackColor;
    [self.tableView registerClass:[JFImageTitleCenterCell class] forCellReuseIdentifier:NSStringFromClass(JFImageTitleCenterCell.class)];
    [self.bgView addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.top.trailing.bottom.mas_equalTo(self.bgView);
    }];
    
    
}
 
#pragma mark - tableView delegate

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    
    return 1;
    
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    
    return self.titleArray.count;
    
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    JFImageTitleCenterCell *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(JFImageTitleCenterCell.class)];
    
    cell.backgroundColor = [UIColor colorWithHexStr:@"#000000"];
    NSDictionary *info = [self.titleArray objectAtIndex:indexPath.row];
    cell.lbTitle.text = [info objectForKey:@"funName"];
    if ([info objectForKey:@"icon"]) {
        cell.leftIcon.image = [UIImage imageNamed:[info objectForKey:@"icon"]];
        [cell cellWihtIcon:YES];
    }else{
        [cell cellWihtIcon:NO];
    }
    
    return cell;
    
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 38;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.alertResult) {
        self.alertResult(indexPath.row);
        [self dismiss];
        
    }
    [self removeFromSuperview];
}

 

- (void)creatShowAnimation
{
    
    self.bgView.transform = CGAffineTransformMakeScale(0.90, 0.90);
    
    [UIView animateWithDuration:0.25 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:1 options:UIViewAnimationOptionCurveLinear animations:^{
        
        self.bgView.transform = CGAffineTransformMakeScale(1.0, 1.0);
        
    } completion:^(BOOL finished) {
        
    }];
}
-(void)dismiss{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    self.bgView.transform = CGAffineTransformMakeScale(1.0, 1.0);
    
    [UIView animateWithDuration:0.20 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:1 options:UIViewAnimationOptionCurveLinear animations:^{
        
        self.bgView.transform = CGAffineTransformMakeScale(0.0, 0.0);
    } completion:^(BOOL finished) {
        
        [self removeFromSuperview];
        
    }];
    
}

-(void)forceDismiss{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    self.bgView.transform = CGAffineTransformMakeScale(1.0, 1.0);
    [UIView animateWithDuration:0 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:1 options:UIViewAnimationOptionCurveLinear animations:^{
        self.bgView.transform = CGAffineTransformMakeScale(0.0, 0.0);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
