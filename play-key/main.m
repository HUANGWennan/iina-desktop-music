#import <Cocoa/Cocoa.h>
#include <string.h>
static NSString *setting(NSString *key, NSString *fallback);
#include "shuffle.h"
static CFMachPortRef tap;
static NSString *path;
static NSString *setting(NSString *key, NSString *fallback) {
 NSString *value=[NSUserDefaults.standardUserDefaults stringForKey:key];
 return (value.length ? value : fallback).stringByExpandingTildeInPath;
}
static BOOL idle(void){
 NSString *r=setting(@"AdapterResources", @"/Applications/Atoll.app/Contents/Resources");
 NSTask *task=[NSTask new];
 task.executableURL=[NSURL fileURLWithPath:@"/usr/bin/perl"];
 task.arguments=@[[r stringByAppendingPathComponent:@"mediaremote-adapter.pl"],[r stringByAppendingPathComponent:@"MediaRemoteAdapter.framework"],@"get"];
 NSPipe *pipe=[NSPipe pipe];task.standardOutput=pipe;
 task.standardError=[NSFileHandle fileHandleWithNullDevice];
 if(![task launchAndReturnError:NULL])return NO;
 dispatch_semaphore_t done=dispatch_semaphore_create(0);
 __block BOOL empty=NO;
 dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED,0),^{
 @autoreleasepool{
 NSData *data=[pipe.fileHandleForReading readDataToEndOfFile];
 [task waitUntilExit];
 empty=task.terminationStatus==0 && [data isEqualToData:[@"null\n" dataUsingEncoding:NSUTF8StringEncoding]];
 dispatch_semaphore_signal(done);
 }});
 if(dispatch_semaphore_wait(done,dispatch_time(DISPATCH_TIME_NOW,250*NSEC_PER_MSEC))){
 if(task.running)[task terminate];return NO;
 }
 return empty;
}

static CGEventRef cb(CGEventTapProxy p,CGEventType t,CGEventRef e,void*x){
 static BOOL handled=NO;
 if(t==kCGEventTapDisabledByTimeout||t==kCGEventTapDisabledByUserInput){CGEventTapEnable(tap,true);return e;}
 if(t!=14)return e;
 @autoreleasepool{
 NSEvent *n=[NSEvent eventWithCGEvent:e];
 if(n.subtype!=8 || (n.data1>>16)!=16)return e;
 int code=(n.data1>>8)&255;
 if(code==11){BOOL prior=handled;handled=NO;return prior?NULL:e;}
 if(code!=10)return e;
 if(n.data1&1)return handled?NULL:e;
 handled=NO;
 if(![[NSFileManager defaultManager]fileExistsAtPath:path]||!idle())return e;
 handled=YES;
 dispatch_async(dispatch_get_main_queue(),^{
 if(!idle())return;
 NSURL *folder=shuffledPlaylist(); if(!folder)return;
 NSURL *app=[NSURL fileURLWithPath:path];
 NSWorkspaceOpenConfiguration *cfg=[NSWorkspaceOpenConfiguration configuration];
 cfg.activates=NO;
 [[NSWorkspace sharedWorkspace] openURLs:@[folder] withApplicationAtURL:app configuration:cfg completionHandler:^(NSRunningApplication *running,NSError *err){
   if(err)NSLog(@"IINA playlist open error %ld",(long)err.code);
 }];
 });
 return NULL;
 }}
static void install(void){
 if(tap||!AXIsProcessTrusted())return;
 tap=CGEventTapCreate(kCGSessionEventTap,kCGHeadInsertEventTap,kCGEventTapOptionDefault,CGEventMaskBit(14),cb,NULL);
 if(!tap)return;
 CFRunLoopSourceRef s=CFMachPortCreateRunLoopSource(NULL,tap,0);
 CFRunLoopAddSource(CFRunLoopGetMain(),s,kCFRunLoopCommonModes);CFRelease(s);
 puts("ready");fflush(stdout);
}
int main(int argc,char **argv){@autoreleasepool{
 path=setting(@"IINAAppPath", @"/Applications/IINA.app");
 if(argc==2 && !strcmp(argv[1],"--check-playlist")) return shuffledPlaylist() ? 0 : 1;
 if(argc>1) return 2;
 [NSApplication sharedApplication];
 if(!AXIsProcessTrusted())AXIsProcessTrustedWithOptions((__bridge CFDictionaryRef)@{(__bridge NSString*)kAXTrustedCheckOptionPrompt:@YES});
 install();
 [NSTimer scheduledTimerWithTimeInterval:2 repeats:YES block:^(NSTimer*t){install();if(tap)[t invalidate];}];
 [NSApp run];}}
