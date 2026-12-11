//
//  AlarmAreaTypeView.m
//  FunSDKDemo
//
//  Created by 杨翔 on 2017/5/4.
//  Copyright © 2017年 Megatron. All rights reserved.
//

#import "AlarmAreaTypeView.h"
#import <Masonry/Masonry.h>

#define LineWidth 1.0
#define BACKVIEWCGCOLOR [UIColor colorWithRed:214/255.0 green:214/255.0 blue:214/255.0 alpha:1].CGColor
#define BACKVIEWCOLOR [UIColor colorWithRed:214/255.0 green:214/255.0 blue:214/255.0 alpha:1]
@interface AlarmAreaTypeView ()

//MARK:便于撤销选择状态
@property (nonatomic,strong) NSMutableArray *arrayBtn;
@property (nonatomic,strong) NSMutableArray *arrayLabel;


/// 只有沿着箭头的方向，跨过警戒线才会产生报警
@property (nonatomic, strong) UIImageView *voiceImageView;
@property (nonatomic, strong) UILabel *alarmEventLable;


@property (nonatomic, strong) UIView *restoreAndRollBackContentView;

@end

@implementation AlarmAreaTypeView

-(UIView *)detailView{
    if (!_detailView) {
        _detailView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH, 40)];
        _detailView.backgroundColor = [UIColor whiteColor];
        if (self.alarmType == DrawType_PEA_Line) {
//            [self createHelpViewWithDetail:TS("alert_line_trigger_direction")];
        }else if (self.alarmType == DrawType_PEA_Area){
            if (self.directArray.count > 1) {
                UIButton *leftBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH/2, 40)];
                [leftBtn setTitle:TS("TR_Alert_Shape_Area") forState:UIControlStateNormal];
                [leftBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                leftBtn.titleLabel.font = [UIFont systemFontOfSize:16];
                
                UIButton *rightBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 0, SCREEN_WIDTH/2, 40)];
                [rightBtn setTitle:TS("alert_line_trigger_direction") forState:UIControlStateNormal];
                [rightBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                [rightBtn addTarget:self action:@selector(chooseAlarmOrientation) forControlEvents:UIControlEventTouchUpInside];
                rightBtn.titleLabel.font = [UIFont systemFontOfSize:16];
                
                UIView *line = [[UIView alloc] initWithFrame:CGRectMake(SCREEN_WIDTH/2, 5, 1, 30)];
                line.backgroundColor = [UIColor colorWithRed:214/255.0 green:214/255.0 blue:214/255.0 alpha:1];
                
                [_detailView addSubview:leftBtn];
                [_detailView addSubview:rightBtn];
                [_detailView addSubview:line];
            }else{
//                [self createHelpViewWithDetail:TS("TR_Alert_Shape_Area")];
            }
        }else if (self.alarmType == DrawType_OSC_Stay){
//            [self createHelpViewWithDetail:TS("application_scenarios")];
        }else if (self.alarmType == DrawType_OSC_Move){
//            [self createHelpViewWithDetail:TS("application_scenarios")];
        }
    }
        return _detailView;
}

-(void)createHelpViewWithDetail:(NSString *)info{
    UILabel *infoLab = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH - 20, 40)];
    infoLab.text = info;
    [_detailView addSubview:infoLab];
    infoLab.textAlignment = NSTextAlignmentCenter;
}

#pragma mark - 控件get方法
-(UIScrollView *)scenariosScrollView{
    if (!_scenariosScrollView) {
        _scenariosScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 56, SCREEN_WIDTH, 150)];
        if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
            _scenariosScrollView.frame = CGRectMake(0, 56, SCREEN_WIDTH, 150);
        }
        UIView *contentView;
        if (self.alarmType == DrawType_PEA_Line) {
            contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,SCREEN_WIDTH, 150)];
            if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
                contentView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 150);
            }
            
            for (int i = 0; i < self.directArray.count; i++) {
                UIButton *scenariosBtn = [self creatPartViewWithIndex:i withScenariosCount:(int)self.directArray.count];
                [contentView addSubview:scenariosBtn];
            }
        }else if (self.alarmType == DrawType_PEA_Area){
            contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,6*85+10*4+15*2,150)];
            if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
                contentView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 150);
            }
            for (int i = 0; i < self.areaShapeArray.count; i++) {
                UIButton *scenariosBtn = [self creatPartViewWithIndex:i withScenariosCount:(int)self.areaShapeArray.count];
                [contentView addSubview:scenariosBtn];
            }
        }else if (self.alarmType == DrawType_OSC_Stay){
            contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH,(SCREEN_WIDTH - 50)/4+10)];
            if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
                contentView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 105);
            }
            for (int i = 0; i < 4; i++) {
                UIButton *scenariosBtn= [self creatPartViewWithIndex:i withScenariosCount:4];
                [contentView addSubview:scenariosBtn];
            }
        }else if (self.alarmType == DrawType_OSC_Move){
            contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, SCREEN_WIDTH,(SCREEN_WIDTH - 50)/4+10)];
            if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
                contentView.frame = CGRectMake(0, 0, SCREEN_WIDTH, 105);
            }
            for (int i = 0; i < 4; i++) {
                UIButton *scenariosBtn = [self creatPartViewWithIndex:i withScenariosCount:4];
                [contentView addSubview:scenariosBtn];
            }
        }
        
        _scenariosScrollView.bounces = NO;
        _scenariosScrollView.showsHorizontalScrollIndicator = NO;
        [_scenariosScrollView addSubview:contentView];
        _scenariosScrollView.contentSize = contentView.frame.size;
    }
    return _scenariosScrollView;
}

#pragma mark - 对象初始化
-(instancetype)initWithFrame:(CGRect)frame{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor colorWithRed:242/255.0 green:242/255.0 blue:242/255.0 alpha:1];
    }
    return self;
}

#pragma mark - 配置子视图
-(void)configSubView{
    [self.detailView addSubview:self.restoreAndRollBackContentView];
    [self.restoreAndRollBackContentView addSubview:self.cancelBtn];
    [self.restoreAndRollBackContentView addSubview:self.btnRollBack];
    
    [self addSubview:self.voiceImageView];
    [self addSubview:self.detailView];
    [self addSubview:self.completeBtn];
    [self addSubview:self.alarmEventLable];
    [self addSubview:self.scenariosScrollView];
    
    [self.voiceImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.alarmEventLable.mas_centerY);
        make.right.mas_equalTo(self.alarmEventLable.mas_left).mas_offset(-5);
        make.width.equalTo(@18);
        make.height.equalTo(@18);
    }];
    
    
    CGRect stringRect = [self.alarmEventLable.text boundingRectWithSize:CGSizeMake(MAXFLOAT, 40) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14]} context:nil];

    [self.alarmEventLable mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.scenariosScrollView.mas_bottom).offset(20);
        make.centerX.equalTo(self).offset(10);
        make.width.mas_equalTo(MIN(stringRect.size.width+10, SCREEN_WIDTH * 0.8));
//        make.height.equalTo(@40);
    }];
    
    [self.restoreAndRollBackContentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.detailView);
    }];
    
    //还原
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(@150);
        make.height.equalTo(@40);
        make.right.mas_equalTo(self.restoreAndRollBackContentView.mas_centerX).mas_offset(-5);
        make.top.mas_equalTo(self.restoreAndRollBackContentView);
    }];
    
//    UIView *view = [[UIView alloc] init];
//    [self.restoreAndRollBackContentView addSubview:view];
//    [view mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(self.restoreAndRollBackContentView.mas_centerX);
//        make.width.mas_equalTo(LineWidth);
//        make.height.equalTo(self.cancelBtn);
//        make.bottom.equalTo(self.cancelBtn.mas_bottom);
//    }];
//    view.backgroundColor = [UIColor colorWithRed:214/255.0 green:214/255.0 blue:214/255.0 alpha:1];
    
    //撤销
    [self.btnRollBack mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(self.cancelBtn);
        make.height.equalTo(self.cancelBtn);
        make.bottom.equalTo(self.cancelBtn.mas_bottom);
        make.left.equalTo(self.cancelBtn.mas_right);
    }];
    //完成
    [self.completeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(30);
        make.height.equalTo(@45);
        make.bottom.mas_equalTo(-20);
        make.right.equalTo(self).offset(-30);
    }];
}

-(void)setAlarmType:(enum DrawType)alarmType{
    _alarmType = alarmType;
    [self configSubView];
}

-(UIButton *)creatPartViewWithIndex:(int)index withScenariosCount:(int)scenariosCount{
    BOOL chinese =  NO;
    NSArray *languages = [NSLocale preferredLanguages];
    NSString *currentLanguage = [languages objectAtIndex:0];
    if ([currentLanguage hasPrefix:@"zh-Hans"] || [currentLanguage hasPrefix:@"zh-Hant"]) {
        chinese = YES;
    }
    UIButton *sceneBtn = [[UIButton alloc] init];
    [sceneBtn.layer setBorderColor:BACKVIEWCGCOLOR];
    int indexTag = index;
    if (self.alarmType == DrawType_PEA_Line) {
        indexTag = [[self.directArray objectAtIndex:index] intValue];
    }else if (self.alarmType == DrawType_PEA_Area){
        indexTag = [[self.areaShapeArray objectAtIndex:index] intValue];
        indexTag = indexTag -2;
    }
    
    sceneBtn.tag =  ((int)self.alarmType + 1) * 100 + indexTag + 1;
//    [sceneBtn.layer setMasksToBounds:YES];
//    [sceneBtn.layer setBorderWidth:1];
    [sceneBtn addTarget:self action:@selector(didSelectScene:) forControlEvents:UIControlEventTouchUpInside];
    
    UILabel *textLable;
    UIButton *backBtn;
    
    if (self.alarmType == DrawType_PEA_Line) {
        if (scenariosCount == 1) {
            index = 1;
        }
        sceneBtn.frame = CGRectMake(30 +((SCREEN_WIDTH - 120)/3 +30) * index, (((SCREEN_WIDTH - 20)*33/113) -(SCREEN_WIDTH - 80)*33/113)/2, (SCREEN_WIDTH - 120)/3, (SCREEN_WIDTH - 120)/3 + 42);
        backBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, (SCREEN_WIDTH - 120)/3,(SCREEN_WIDTH - 120)/3)];
        textLable = [[UILabel alloc] initWithFrame:CGRectMake(0, (SCREEN_WIDTH - 120)/3, (SCREEN_WIDTH - 120)/3, 42)];
        [backBtn.layer setMasksToBounds:YES];
        [backBtn.layer setCornerRadius:10];
        backBtn.backgroundColor = [UIColor whiteColor];

        NSString *preImageName = [NSString stringWithFormat:@"line_%d.png",indexTag+1];
        NSString *selectImageName = [NSString stringWithFormat:@"line_%d_pre.png",indexTag+1];
        if (preImageName) {
            [backBtn setImage:[UIImage imageNamed:preImageName] forState:UIControlStateNormal];
            [backBtn setImage:[UIImage imageNamed:selectImageName] forState:UIControlStateSelected];
        }else{
            [backBtn setBackgroundColor:[UIColor whiteColor]];
        }
        
        [sceneBtn addSubview:backBtn];

        textLable.textColor = UIColor.blackColor;
        textLable.textAlignment = NSTextAlignmentCenter;
        textLable.font = [UIFont systemFontOfSize:12];
        if (chinese) {
            textLable.font = [UIFont systemFontOfSize:14];
        }
        textLable.numberOfLines = 2;
        if (indexTag == 0) {
            textLable.text = TS("smart_analyze_line_left");
        }else if (indexTag == 1){
            textLable.text = TS("smart_analyze_line_right");
        }else if (indexTag == 2){
            textLable.text = TS("smart_analyze_line_middle");
        }
        
        //保证sizetofit后 还是能够居中的处理
        CGFloat widthBefore = textLable.frame.size.width;
        [textLable sizeToFit];
        
        textLable.frame = CGRectMake((widthBefore - textLable.frame.size.width)*0.5, textLable.frame.origin.y, textLable.frame.size.width, textLable.frame.size.height);
        
        [self.arrayBtn addObject:backBtn];
        [self.arrayLabel addObject:textLable];
    }else if (self.alarmType == DrawType_PEA_Area){
        sceneBtn.frame = CGRectMake(15 + (85 + 10)*index, 10, 85,150);
        backBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 85,85)];
        textLable = [[UILabel alloc] initWithFrame:CGRectMake(10, 85, 85, 42)];
        [backBtn.layer setMasksToBounds:YES];
        [backBtn.layer setCornerRadius:10];
        backBtn.backgroundColor = [UIColor whiteColor];
        
        NSString *preImageName = [NSString stringWithFormat:@"area_%d.png",indexTag + 1];
        NSString *selectImageName = [NSString stringWithFormat:@"area_%d_pre.png",indexTag+1];
        if (preImageName) {
            [backBtn setImage:[UIImage imageNamed:preImageName] forState:UIControlStateNormal];
            [backBtn setImage:[UIImage imageNamed:selectImageName] forState:UIControlStateSelected];
        }else{
            [backBtn setBackgroundColor:[UIColor whiteColor]];
        }
        
        [sceneBtn addSubview:backBtn];
        textLable.textColor = UIColor.blackColor;
        textLable.textAlignment = NSTextAlignmentCenter;
        textLable.font = [UIFont systemFontOfSize:10];
        textLable.numberOfLines = 2;
        if (chinese) {
            textLable.font = [UIFont systemFontOfSize:14];
        }
        if (indexTag == 0) {
            textLable.text = TS("smart_analyze_shape_triangle");
        }else if (indexTag == 1){
            textLable.text = TS("smart_analyze_shape_rectangle");
        }else if (indexTag == 2){
            textLable.text = TS("smart_analyze_shape_pentagram");
        }else if (indexTag == 3){
            textLable.text = TS("smart_analyze_shape_l_sel");
        }else if (indexTag == 4){
            textLable.text = TS("smart_analyze_shape_concave");
        }else if (indexTag == 5){
            textLable.text = TS("smart_analyze_shape_customize");
        }
        //保证sizetofit后 还是能够居中的处理
        CGFloat widthBefore = textLable.frame.size.width;
        [textLable sizeToFit];
        
        textLable.frame = CGRectMake((widthBefore - textLable.frame.size.width)*0.5, textLable.frame.origin.y, textLable.frame.size.width, textLable.frame.size.height);
        [self.arrayBtn addObject:backBtn];
        [self.arrayLabel addObject:textLable];
    }else if (self.alarmType == DrawType_OSC_Stay){
        sceneBtn.frame = CGRectMake(10 + ((SCREEN_WIDTH - 50)/4 + 10)*index, 10, (SCREEN_WIDTH - 50)/4,(SCREEN_WIDTH - 50)/4+10);
        backBtn = [[UIButton alloc] initWithFrame:CGRectMake(0,0,(SCREEN_WIDTH - 50)/4,(SCREEN_WIDTH - 50)/4 - 20)];
        textLable = [[UILabel alloc] initWithFrame:CGRectMake(0, (SCREEN_WIDTH - 50)/4 - 20, (SCREEN_WIDTH - 50)/4, 20)];
        
        
        if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
            sceneBtn.frame = CGRectMake(20 + ((SCREEN_WIDTH - 81.25 * 4 - 40)/3 + 81.25)* index , 10, 81.25, 81.25);
            backBtn = [[UIButton alloc] initWithFrame:CGRectMake(0,0,81.25,61.25)];
            textLable = [[UILabel alloc] initWithFrame:CGRectMake(0, 61.25, 81.25, 20)];
            
        }

        NSString *preImageName;
        if (index != 3) {
            preImageName = [NSString stringWithFormat:@"stay%d.png",index];
        }else{
            preImageName = @"ic_Area5.png";
            [backBtn setBackgroundColor:[UIColor grayColor]];
        }
        [backBtn setBackgroundImage:[UIImage imageNamed:preImageName] forState:UIControlStateNormal];
        
        [sceneBtn addSubview:backBtn];
        
        
        textLable.backgroundColor = [UIColor blackColor];
        textLable.textAlignment = NSTextAlignmentCenter;
        textLable.font = [UIFont systemFontOfSize:10];
        textLable.numberOfLines = 2;
        if (chinese) {
            textLable.font = [UIFont systemFontOfSize:14];
        }
        textLable.textColor = [UIColor whiteColor];
        if (index == 0) {
            textLable.text = TS("smart_analyze_store_car");
        }else if (index == 1){
            textLable.text = TS("smart_analyze_forbidden_parking");
        }else if (index == 2){
            textLable.text = TS("smart_analyze_corridor");
        }else if (index == 3){
            textLable.text = TS("smart_analyze_shape_customize");
        }
        //保证sizetofit后 还是能够居中的处理
        CGFloat widthBefore = textLable.frame.size.width;
        [textLable sizeToFit];
        
        textLable.frame = CGRectMake((widthBefore - textLable.frame.size.width)*0.5, textLable.frame.origin.y, textLable.frame.size.width, textLable.frame.size.height);
    }else if (self.alarmType == DrawType_OSC_Move){
        sceneBtn.frame = CGRectMake(10 + ((SCREEN_WIDTH - 50)/4 + 10)*index, 10, (SCREEN_WIDTH - 50)/4,(SCREEN_WIDTH - 50)/4+10);
        backBtn = [[UIButton alloc] initWithFrame:CGRectMake(0,0,(SCREEN_WIDTH - 50)/4,(SCREEN_WIDTH - 50)/4 - 20)];
        textLable = [[UILabel alloc] initWithFrame:CGRectMake(0, (SCREEN_WIDTH - 50)/4 - 20, (SCREEN_WIDTH - 50)/4, 20)];

        if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
            sceneBtn.frame = CGRectMake(20 + ((SCREEN_WIDTH - 81.25 * 4 - 40)/3 + 81.25)* index , 10, 81.25, 81.25);
            backBtn = [[UIButton alloc] initWithFrame:CGRectMake(0,0,81.25,61.25)];
            textLable = [[UILabel alloc] initWithFrame:CGRectMake(0, 61.25, 81.25, 20)];
            
        }

        NSString *preImageName;
        if (index != 3) {
            preImageName = [NSString stringWithFormat:@"remove%d.png",index];
        }else{
            preImageName = @"ic_Area5.png";
            [backBtn setBackgroundColor:[UIColor grayColor]];
        }
        [backBtn setBackgroundImage:[UIImage imageNamed:preImageName] forState:UIControlStateNormal];
        
        [sceneBtn addSubview:backBtn];
        
        
        textLable.backgroundColor = [UIColor blackColor];
        textLable.textAlignment = NSTextAlignmentCenter;
        textLable.font = [UIFont systemFontOfSize:10];
        textLable.numberOfLines = 2;
        if (chinese) {
            textLable.font = [UIFont systemFontOfSize:14];
        }
        textLable.textColor = [UIColor whiteColor];
        if (index == 0) {
            textLable.text = TS("smart_analyze_jewelry");
        }else if (index == 1){
            textLable.text = TS("smart_analyze_baby_room");
        }else if (index == 2){
            textLable.text = TS("smart_analyze_book_room");
        }else if (index == 3){
            textLable.text = TS("smart_analyze_shape_customize");
        }
        //保证sizetofit后 还是能够居中的处理
        CGFloat widthBefore = textLable.frame.size.width;
        [textLable sizeToFit];
        
        textLable.frame = CGRectMake((widthBefore - textLable.frame.size.width)*0.5, textLable.frame.origin.y, textLable.frame.size.width, textLable.frame.size.height);
    }
    textLable.tag = (self.alarmType + 1) * 100 + indexTag + 2001;
    backBtn.tag =  (self.alarmType + 1) * 100 + indexTag + 1001;
    [backBtn addTarget:self action:@selector(didSelectScene:) forControlEvents:UIControlEventTouchUpInside];
    [sceneBtn addSubview:textLable];
    
    if (self.alarmType == DrawType_PEA_Line && chinese == NO) {
        [textLable mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(sceneBtn);
            make.right.equalTo(sceneBtn);
            make.height.mas_equalTo(((SCREEN_WIDTH - 80)*33/113+50 - (SCREEN_WIDTH - 80)/3));
            make.bottom.equalTo(sceneBtn);
        }];
    }else{
        [textLable mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(sceneBtn);
            make.right.equalTo(sceneBtn);
            make.top.mas_equalTo(backBtn.mas_bottom);
            make.bottom.equalTo(sceneBtn).mas_offset(0);
        }];
    }

    return sceneBtn;
}

-(void)didSelectScene:(UIButton *)sender{
    
    int btnTag;
    if (sender.tag < 1000) {
        btnTag = sender.tag + 1000;
    }else{
        btnTag = sender.tag;
    }
    
    for (int i = 1101 + self.alarmType * 100; i<1101 + self.alarmType * 100 + 6; i++) {
        UIButton *btn = [self viewWithTag:i];
        UILabel *textLab = (UILabel *)[self viewWithTag: i+ 1000];
        if (btn) {
            if (i != btnTag) {
                btn.selected = NO;
                [btn.layer setBorderColor:[UIColor clearColor].CGColor];
                [btn.layer setBorderWidth:1];
                if (self.alarmType == DrawType_PEA_Line || self.alarmType == DrawType_PEA_Area) {
                    textLab.textColor = UIColor.blackColor;
                }else{
                    textLab.textColor = [UIColor whiteColor];
                }
                
            }else{
                btn.selected = YES;
                [btn.layer setBorderColor:UIColor.blackColor.CGColor];
                [btn.layer setBorderWidth:1];
                if (btn.selected) {
                    textLab.textColor = UIColor.blackColor;
                }else{
                    if (self.alarmType == DrawType_PEA_Line || self.alarmType == DrawType_PEA_Area) {
                        textLab.textColor = UIColor.blackColor;
                    }else{
                        textLab.textColor = [UIColor whiteColor];
                    }
                }
            }
        }
    }

    if (self.delegate && [self.delegate respondsToSelector:@selector(selectScenarios:)]) {
        [self.delegate selectScenarios:sender.tag>1000?sender.tag - 1000:sender.tag];
        self.cancelBtn.selected = NO;
        self.cancelBtn.userInteractionEnabled = YES;
    }
}

//MARK: - 撤回操作时需要选中对应的按钮
- (void)rollBackWithType:(int)type{
    int btnTag = type + 1000;
    
    if (type == 0) {
        btnTag = (1198 + self.areaNumFirst);
    }
    
    for (int i = 1101 + self.alarmType * 100; i<1101 + self.alarmType * 100 + 6; i++) {
        UIButton *btn = [self viewWithTag:i];
        UILabel *textLab = (UILabel *)[self viewWithTag: i+ 1000];
        if (btn) {
            if (i != btnTag) {
                btn.selected = NO;
                [btn.layer setBorderColor:[UIColor clearColor].CGColor];
                [btn.layer setBorderWidth:1];
                if (self.alarmType == DrawType_PEA_Line || self.alarmType == DrawType_PEA_Area) {
                    textLab.textColor = UIColor.blackColor;
                }else{
                    textLab.textColor = [UIColor whiteColor];
                }
                
            }else{
                btn.selected = YES;
                [btn.layer setBorderColor:UIColor.blackColor.CGColor];
                [btn.layer setBorderWidth:1];
                if (btn.selected) {
                    textLab.textColor = UIColor.blackColor;;
                }else{
                    if (self.alarmType == DrawType_PEA_Line || self.alarmType == DrawType_PEA_Area) {
                        textLab.textColor = UIColor.blackColor;
                    }else{
                        textLab.textColor = [UIColor whiteColor];
                    }
                }
            }
        }
    }
}

- (void)makeSelectedTag:(int)tag{
    int btnTag = tag;
       
       for (int i = 1101 + self.alarmType * 100; i<1101 + self.alarmType * 100 + 6; i++) {
           UIButton *btn = [self viewWithTag:i];
           UILabel *textLab = (UILabel *)[self viewWithTag: i+ 1000];
           if (btn) {
               if (i != btnTag) {
                   btn.selected = NO;
                   [btn.layer setBorderColor:[UIColor clearColor].CGColor];
                   [btn.layer setBorderWidth:1];
                   if (self.alarmType == DrawType_PEA_Line || self.alarmType == DrawType_PEA_Area) {
                       textLab.textColor = UIColor.blackColor;
                   }else{
                       textLab.textColor = [UIColor whiteColor];
                   }
                   
               }else{
                   btn.selected = YES;
                   [btn.layer setBorderColor:UIColor.blackColor.CGColor];
                   [btn.layer setBorderWidth:1];
                   if (btn.selected) {
                       textLab.textColor = UIColor.blackColor;
                   }else{
                       if (self.alarmType == DrawType_PEA_Line || self.alarmType == DrawType_PEA_Area) {
                           textLab.textColor = UIColor.blackColor;
                       }else{
                           textLab.textColor = [UIColor whiteColor];
                       }
                   }
               }
           }
       }
}

/**隐藏区域方向提示*/
- (void)hideAreaDirectionTip:(BOOL)hide{
    self.alarmEventLable.hidden = hide;
    self.voiceImageView.hidden = hide;
    if (self.alarmEventLable.text.length == 0) {
        self.alarmEventLable.hidden = YES;
        self.voiceImageView.hidden = YES;
    }
}

#pragma mark - 控件get方法
-(UIButton *)cancelBtn{
    if (!_cancelBtn) {
        _cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cancelBtn setTitle:TS("smart_analyze_restore") forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:UIColorFromHex(0xBDC1C7) forState:UIControlStateSelected];
        [_cancelBtn setImage:[UIImage imageNamed:@"ic_set_region_restore"] forState:UIControlStateNormal];
        [_cancelBtn setImage:[UIImage imageNamed:@"ic_set_region_restore_n"] forState:UIControlStateSelected];

        _cancelBtn.selected = YES;
        _cancelBtn.titleLabel.numberOfLines = 2;
        _cancelBtn.userInteractionEnabled = NO;
        _cancelBtn.backgroundColor = [UIColor clearColor];
        [_cancelBtn addTarget:self action:@selector(cancelOperations) forControlEvents:UIControlEventTouchUpInside];
        _cancelBtn.titleLabel.textAlignment = NSTextAlignmentCenter;
        _cancelBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        _cancelBtn.titleEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 0);
//        _cancelBtn.tintColor = [UIColor clearColor];
    }
    return _cancelBtn;
}

- (UIButton *)btnRollBack{
    if (!_btnRollBack) {
        _btnRollBack = [UIButton buttonWithType:UIButtonTypeCustom];
        [_btnRollBack setTitle:TS("smart_analyze_revoke") forState:UIControlStateNormal];
        [_btnRollBack setTitleColor:UIColorFromHex(0xBDC1C7) forState:UIControlStateSelected];
        [_btnRollBack setImage:[UIImage imageNamed:@"ic_set_region_revoke"] forState:UIControlStateNormal];
        [_btnRollBack setImage:[UIImage imageNamed:@"ic_set_region_revoke_n"] forState:UIControlStateSelected];
        _btnRollBack.selected = YES;
        _btnRollBack.titleLabel.numberOfLines = 2;
        _btnRollBack.userInteractionEnabled = NO;
        [_btnRollBack setContentHorizontalAlignment:UIControlContentHorizontalAlignmentCenter];
        [_btnRollBack addTarget:self action:@selector(rollBackClicked) forControlEvents:UIControlEventTouchUpInside];
        _btnRollBack.backgroundColor = [UIColor clearColor];
        _btnRollBack.titleLabel.textAlignment = NSTextAlignmentCenter;
        _btnRollBack.titleLabel.font = [UIFont systemFontOfSize:14];
        _btnRollBack.titleEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 0);

//        _btnRollBack.tintColor = [UIColor clearColor];
    }
    
    return _btnRollBack;
}
-(void)cancelOperations{
    if (self.cancelBtn.selected) {
        return;
    }
    
    if (self.delegate && [self.delegate respondsToSelector:@selector(cancelSelectScene)] ) {
        [self.delegate cancelSelectScene];
    }
}

- (void)rollBackClicked{
    if (self.delegate && [self.delegate respondsToSelector:@selector(rollBackAction)]) {
        [self.delegate rollBackAction];
    }
}

-(void)chooseAlarmOrientation{
    if (self.delegate && [self.delegate respondsToSelector:@selector(selectAlarmOrientation)] ) {
        [self.delegate selectAlarmOrientation];
    }
}

#pragma mark - 控件get方法
-(UIButton *)completeBtn{
    if (!_completeBtn) {
        _completeBtn = [[UIButton alloc] initWithFrame:CGRectMake(SCREEN_WIDTH - 80, 165, 60, 40)];
        if ([[UIDevice currentDevice] userInterfaceIdiom] == UIUserInterfaceIdiomPad) {
            _completeBtn.frame = CGRectMake(SCREEN_WIDTH - 80, 150, 60, 40 );
        }
        
        [_completeBtn setTitle:TS("Done") forState:UIControlStateNormal];
        [_completeBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_completeBtn
         setContentHorizontalAlignment:UIControlContentHorizontalAlignmentCenter];
        _completeBtn.layer.cornerRadius = 22.5;
        _completeBtn.layer.masksToBounds = YES;
        _completeBtn.titleLabel.numberOfLines = 2;
        [_completeBtn addTarget:self action:@selector(completeOperations) forControlEvents:UIControlEventTouchUpInside];
        [_completeBtn setBackgroundColor:UIColor.whiteColor];
        
    }
    return _completeBtn;
}

-(void)completeOperations{
    if (self.delegate && [self.delegate respondsToSelector:@selector(compliteSelectScene)] ) {
        [self.delegate compliteSelectScene];
    }
}

- (NSMutableArray *)arrayBtn{
    if (!_arrayBtn) {
        _arrayBtn = [NSMutableArray arrayWithCapacity:0];
    }
    
    return _arrayBtn;
}

- (NSMutableArray *)arrayLabel{
    if (!_arrayLabel) {
        _arrayLabel = [NSMutableArray arrayWithCapacity:0];
    }
    
    return _arrayLabel;
}

//MARK:取消选中状态
- (void)unSelectedButton{
    for (int i = 0; i < self.arrayBtn.count; i ++) {
        UIButton *btn = [self.arrayBtn objectAtIndex:i];
        btn.selected = NO;
    }
    
    for (int i = 0; i < self.arrayLabel.count; i ++) {
        UILabel *lb = [self.arrayLabel objectAtIndex:i];
        lb.textColor = [UIColor blackColor];
    }

}

-(UIImageView *)voiceImageView{
    if (!_voiceImageView) {
        _voiceImageView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_set_hint"]];
        
        _voiceImageView.hidden = NO;
        if (self.alarmType == DrawType_PEA_Area) {
            if (self.directArray.count > 1){
                _voiceImageView.hidden = YES;
            }else if ([self.directArray.firstObject intValue] != 1){
                _voiceImageView.hidden = YES;
            }
        }
    }
    return _voiceImageView;
}

-(UILabel *)alarmEventLable{
    if (!_alarmEventLable) {
        _alarmEventLable = [[UILabel alloc] init];
        
        _alarmEventLable.hidden = NO;
        if (self.alarmType == DrawType_PEA_Line) {
            _alarmEventLable.text = TS("TR_Alert_Set_Alert_Line_Tip");
        }else if (self.alarmType == DrawType_PEA_Area){
            if (self.directArray.count > 1) {
                //如果提示语句和当前画面不符合  那就暂时隐藏掉吧
                _alarmEventLable.hidden = YES;
            }else{
                if ([self.directArray.firstObject intValue] == 1){
                    _alarmEventLable.text = TS("TR_Alert_Set_Application_Scenarios_Tip");
                }else{
                    _alarmEventLable.hidden = YES;
                }
            }
        }else if (self.alarmType == DrawType_OSC_Stay){
            _alarmEventLable.text = TS("TR_Alert_Set_Application_Scenarios_Tip");
        }else if (self.alarmType == DrawType_OSC_Move){
            _alarmEventLable.text = TS("TR_Alert_Set_Application_Scenarios_Tip");
        }

        _alarmEventLable.font = [UIFont systemFontOfSize:14];
        _alarmEventLable.numberOfLines = 0;
        _alarmEventLable.textColor = UIColor.blackColor;
    }
    return _alarmEventLable;
}

-(UIView *)restoreAndRollBackContentView{
    if (!_restoreAndRollBackContentView) {
        _restoreAndRollBackContentView = [[UIView alloc] init];
//        _restoreAndRollBackContentView.layer.cornerRadius = 5;
//        _restoreAndRollBackContentView.layer.borderWidth = LineWidth;
//        [_restoreAndRollBackContentView.layer setBorderColor:BACKVIEWCGCOLOR];
    }
    return _restoreAndRollBackContentView;
}


@end
