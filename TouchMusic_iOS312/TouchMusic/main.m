#import <UIKit/UIKit.h>
#import <MediaPlayer/MediaPlayer.h>

@interface TMAppDelegate : NSObject <UIApplicationDelegate> {
    UIWindow *window;
    UITabBarController *tabs;
    MPMusicPlayerController *player;
}
@end

@interface TMMusicController : UIViewController <MPMediaPickerControllerDelegate> {
    MPMusicPlayerController *player;
    UILabel *titleLabel, *artistLabel;
    UIButton *playButton;
}
- (id)initWithPlayer:(MPMusicPlayerController *)p;
@end

@interface TMLyricsController : UIViewController <UIActionSheetDelegate> {
    MPMusicPlayerController *player;
    UITextView *textView;
    NSArray *lines;
    NSTimer *timer;
}
- (id)initWithPlayer:(MPMusicPlayerController *)p;
@end

@interface TMSettingsController : UITableViewController
@end

@implementation TMAppDelegate
- (void)applicationDidFinishLaunching:(UIApplication *)application {
    player = [[MPMusicPlayerController applicationMusicPlayer] retain];
    TMMusicController *music = [[[TMMusicController alloc] initWithPlayer:player] autorelease];
    TMLyricsController *lyrics = [[[TMLyricsController alloc] initWithPlayer:player] autorelease];
    TMSettingsController *settings = [[[TMSettingsController alloc] initWithStyle:UITableViewStyleGrouped] autorelease];
    music.title = @"Music"; lyrics.title = @"Lyrics"; settings.title = @"Settings";
    UINavigationController *m = [[[UINavigationController alloc] initWithRootViewController:music] autorelease];
    UINavigationController *l = [[[UINavigationController alloc] initWithRootViewController:lyrics] autorelease];
    UINavigationController *s = [[[UINavigationController alloc] initWithRootViewController:settings] autorelease];
    m.tabBarItem = [[[UITabBarItem alloc] initWithTitle:@"Music" image:nil tag:0] autorelease];
    l.tabBarItem = [[[UITabBarItem alloc] initWithTitle:@"Lyrics" image:nil tag:1] autorelease];
    s.tabBarItem = [[[UITabBarItem alloc] initWithTitle:@"Settings" image:nil tag:2] autorelease];
    tabs = [[UITabBarController alloc] init];
    tabs.viewControllers = [NSArray arrayWithObjects:m,l,s,nil];
    window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    window.backgroundColor = [UIColor blackColor];
    [window addSubview:tabs.view]; /* iPhone OS 3.x: no UIWindow.rootViewController */
    [window makeKeyAndVisible];
}
- (void)applicationWillTerminate:(UIApplication *)application { [player stop]; }
- (void)dealloc { [player release]; [tabs release]; [window release]; [super dealloc]; }
@end

@implementation TMMusicController
- (id)initWithPlayer:(MPMusicPlayerController *)p { if ((self=[super init])) player=[p retain]; return self; }
- (void)loadView {
    UIView *v=[[UIView alloc] initWithFrame:[[UIScreen mainScreen] applicationFrame]]; v.backgroundColor=[UIColor colorWithWhite:0.08 alpha:1]; self.view=v; [v release];
    titleLabel=[[UILabel alloc] initWithFrame:CGRectMake(10,55,300,35)]; titleLabel.textAlignment=UITextAlignmentCenter; titleLabel.font=[UIFont boldSystemFontOfSize:20]; titleLabel.textColor=[UIColor whiteColor]; titleLabel.backgroundColor=[UIColor clearColor]; titleLabel.text=@"No song selected"; [self.view addSubview:titleLabel];
    artistLabel=[[UILabel alloc] initWithFrame:CGRectMake(10,92,300,25)]; artistLabel.textAlignment=UITextAlignmentCenter; artistLabel.textColor=[UIColor lightGrayColor]; artistLabel.backgroundColor=[UIColor clearColor]; [self.view addSubview:artistLabel];
    UIButton *pick=[UIButton buttonWithType:UIButtonTypeRoundedRect]; pick.frame=CGRectMake(45,145,230,42); [pick setTitle:@"Choose Music" forState:UIControlStateNormal]; [pick addTarget:self action:@selector(choose:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:pick];
    UIButton *prev=[UIButton buttonWithType:UIButtonTypeRoundedRect]; prev.frame=CGRectMake(15,210,90,42); [prev setTitle:@"Previous" forState:UIControlStateNormal]; [prev addTarget:self action:@selector(previous:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:prev];
    playButton=[[UIButton buttonWithType:UIButtonTypeRoundedRect] retain]; playButton.frame=CGRectMake(115,210,90,42); [playButton setTitle:@"Play" forState:UIControlStateNormal]; [playButton addTarget:self action:@selector(toggle:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:playButton];
    UIButton *next=[UIButton buttonWithType:UIButtonTypeRoundedRect]; next.frame=CGRectMake(215,210,90,42); [next setTitle:@"Next" forState:UIControlStateNormal]; [next addTarget:self action:@selector(next:) forControlEvents:UIControlEventTouchUpInside]; [self.view addSubview:next];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:MPMusicPlayerControllerNowPlayingItemDidChangeNotification object:player]; [player beginGeneratingPlaybackNotifications]; [self refresh];
}
- (void)choose:(id)sender { MPMediaPickerController *p=[[MPMediaPickerController alloc] initWithMediaTypes:MPMediaTypeMusic]; p.delegate=self; p.allowsPickingMultipleItems=YES; [self presentModalViewController:p animated:YES]; [p release]; }
- (void)mediaPicker:(MPMediaPickerController *)picker didPickMediaItems:(MPMediaItemCollection *)collection { [self dismissModalViewControllerAnimated:YES]; [player setQueueWithItemCollection:collection]; [player play]; [self refresh]; }
- (void)mediaPickerDidCancel:(MPMediaPickerController *)picker { [self dismissModalViewControllerAnimated:YES]; }
- (void)toggle:(id)sender { if (player.playbackState==MPMusicPlaybackStatePlaying) [player pause]; else [player play]; [self refresh]; }
- (void)previous:(id)sender { [player skipToPreviousItem]; [self refresh]; }
- (void)next:(id)sender { [player skipToNextItem]; [self refresh]; }
- (void)refresh { MPMediaItem *item=player.nowPlayingItem; titleLabel.text=[item valueForProperty:MPMediaItemPropertyTitle] ?: @"No song selected"; artistLabel.text=[item valueForProperty:MPMediaItemPropertyArtist] ?: @""; [playButton setTitle:(player.playbackState==MPMusicPlaybackStatePlaying ? @"Pause" : @"Play") forState:UIControlStateNormal]; }
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; [player endGeneratingPlaybackNotifications]; [player release]; [titleLabel release]; [artistLabel release]; [playButton release]; [super dealloc]; }
@end

static NSInteger TMLyricsCompare(id a, id b, void *context) {
    return [[a objectForKey:@"time"] compare:[b objectForKey:@"time"]];
}

@implementation TMLyricsController
- (id)initWithPlayer:(MPMusicPlayerController *)p { if ((self=[super init])) player=[p retain]; return self; }
- (void)loadView {
    UIView *v=[[UIView alloc] initWithFrame:[[UIScreen mainScreen] applicationFrame]]; v.backgroundColor=[UIColor blackColor]; self.view=v; [v release];
    textView=[[UITextView alloc] initWithFrame:CGRectMake(5,5,310,350)]; textView.backgroundColor=[UIColor blackColor]; textView.textColor=[UIColor whiteColor]; textView.font=[UIFont systemFontOfSize:18]; textView.editable=NO; textView.text=@"Place .lrc files in the app's Documents folder, then tap Load LRC."; [self.view addSubview:textView];
    self.navigationItem.rightBarButtonItem=[[[UIBarButtonItem alloc] initWithTitle:@"Load LRC" style:UIBarButtonItemStyleBordered target:self action:@selector(loadLRC)] autorelease];
}
- (void)loadLRC {
    NSString *docs=[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES) objectAtIndex:0]; NSArray *names=[[NSFileManager defaultManager] contentsOfDirectoryAtPath:docs error:nil]; NSMutableArray *lrc=[NSMutableArray array];
    for (NSString *n in names) if ([[n pathExtension] caseInsensitiveCompare:@"lrc"]==NSOrderedSame) [lrc addObject:n];
    if (![lrc count]) { textView.text=[NSString stringWithFormat:@"No LRC files found. Copy them to:\n%@",docs]; return; }
    UIActionSheet *sheet=[[UIActionSheet alloc] initWithTitle:@"Select lyrics" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:nil]; for (NSString *n in lrc) [sheet addButtonWithTitle:n]; sheet.tag=312; [sheet showInView:self.view]; [sheet release];
}
- (void)actionSheet:(UIActionSheet *)sheet clickedButtonAtIndex:(NSInteger)index {
    if (sheet.tag!=312 || index==0) return; NSString *name=[sheet buttonTitleAtIndex:index]; NSString *docs=[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory,NSUserDomainMask,YES) objectAtIndex:0]; NSString *path=[docs stringByAppendingPathComponent:name]; NSString *raw=[NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil];
    NSMutableArray *parsed=[NSMutableArray array]; for (NSString *row in [raw componentsSeparatedByCharactersInSet:[NSCharacterSet newlineCharacterSet]]) { NSRange r=[row rangeOfString:@"]"]; if (r.location==NSNotFound || r.location<1) continue; NSString *stamp=[row substringWithRange:NSMakeRange(1,r.location-1)]; NSArray *p=[stamp componentsSeparatedByString:@":"]; if ([p count]!=2) continue; double t=[[p objectAtIndex:0] doubleValue]*60.0+[[p objectAtIndex:1] doubleValue]; [parsed addObject:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithDouble:t],@"time",[row substringFromIndex:r.location+1],@"text",nil]]; }
    [parsed sortUsingFunction:TMLyricsCompare context:NULL];
    [lines release]; lines=[parsed copy]; [timer invalidate]; timer=[[NSTimer scheduledTimerWithTimeInterval:0.25 target:self selector:@selector(updateLyrics) userInfo:nil repeats:YES] retain]; [self updateLyrics];
}
- (void)updateLyrics { if (![lines count]) return; double t=player.currentPlaybackTime+[[NSUserDefaults standardUserDefaults] floatForKey:@"LyricsTimeOffset"]; NSInteger active=-1; for (NSInteger i=0;i<[lines count];i++) { if ([[[lines objectAtIndex:i] objectForKey:@"time"] doubleValue]<=t) active=i; else break; } NSMutableString *out=[NSMutableString string]; for (NSInteger i=0;i<[lines count];i++) [out appendFormat:@"%@%@\n",(i==active?@"> ":@"  "),[[lines objectAtIndex:i] objectForKey:@"text"]]; textView.text=out; }
- (void)dealloc { [timer invalidate]; [timer release]; [lines release]; [textView release]; [player release]; [super dealloc]; }
@end

@implementation TMSettingsController
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return section==0?2:2; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return section==0?@"Lyrics preferences":@"Device"; }
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
    static NSString *ident=@"setting"; UITableViewCell *c=[tv dequeueReusableCellWithIdentifier:ident]; if (!c) c=[[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:ident] autorelease];
    if (ip.section==0) { c.selectionStyle=UITableViewCellSelectionStyleNone; c.textLabel.text=(ip.row==0?@"Font size (12–30) — use slider in next revision":@"Lyrics time offset (seconds)"); }
    else { c.textLabel.text=(ip.row==0?@"System settings information":@"About TouchMusic"); c.accessoryType=UITableViewCellAccessoryDisclosureIndicator; }
    return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip { NSString *msg=(ip.row==0 && ip.section==1)?@"A normal app cannot change Wi-Fi, brightness, or system date/time on iPhone OS 3.1.2.":@"TouchMusic prototype for iPhone OS 3.1.2."; UIAlertView *a=[[UIAlertView alloc] initWithTitle:@"TouchMusic" message:msg delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil]; [a show]; [a release]; [tv deselectRowAtIndexPath:ip animated:YES]; }
@end

int main(int argc,char *argv[]) { NSAutoreleasePool *pool=[[NSAutoreleasePool alloc] init]; int result=UIApplicationMain(argc,argv,nil,NSStringFromClass([TMAppDelegate class])); [pool release]; return result; }
