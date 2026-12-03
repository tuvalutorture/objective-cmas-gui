//
//  main.m
//  objectivismas
//
//  Created by Xander Gomez on 9/6/26.
//  Copyright 2026 Xander Gomez. All rights reserved.
//
//  the bigger the lie, the further it goes
//  it's all fun and games til the overthrow
//  when it gets inside
//  and it starts to grow
//  and say goodbye, cause that's the deathblow
//  i'm not giving up
//  that easy
//  i'm not giving up
//  my mind
//  cause the more that you try, the more that they need
//  there's nowhere to hide
//  when they break out the guillot- wait no i'm being told my line is "sigsegv"?
//  well fuck you buddy, we're doing starset today. no, man, come on, just let me have one song
//  no dude i swear just this one i'll do all the other bits properly i swear
//  thank you
//  as i was saying
//  the bigger the lie, the further it goes
//  it's all fun and games til the overthrow
//  when it gets inside
//  and it starts to grow
//  and say goodbye, cause that's the deathblow
//  i'm not giving up
//  that easy
//  i'm not giving up
//  my mind
//  cause the more that you try, the more that they need
//  there's nowhere to hide
//  when they break out the guillotine
//
//  starset - brave new world
//
//  oh also new STARSET album dropping 04/12/26, go check that shit out
//  it's called r e v e l a t 1 0 n s
//  the singles yet far (p a r a d 0 x 1 c, a n n 1 h 1 l a t 0 n, t r a n s f u s 1 0 n, and v 0 y a g e r) have been fucking FIRE
//  so like
//  idk i'm ordering the cd when it drops
//  are you?
//  anyways i fucking love dating my own code in comments
//  uhh
//  idk there'll be more comments here after i listen to it
//  :smiley::thumbsup:

#import <Foundation/Foundation.h>
#import "SIMASRuntime.h"
#import "SIMASStandardLibrary.h"
#import "SIMASList.h"

int main(int argc, const char * argv[]) {
    NSAutoreleasePool *pool = [NSAutoreleasePool new];
    [[SIMASRuntime runtime] registerLibrary:[SIMASStandardLibrary class] withPrefix:@""];
    [[SIMASRuntime runtime] registerLibrary:[SIMASListLibrary class] withPrefix:@"List"];
    if (argc > 1) {
        for (int i = 1; i < argc; i++) {
            NSAutoreleasePool *programPool = [NSAutoreleasePool new];
            NSString *programName = [NSString stringWithUTF8String:argv[i]];
            NSString *program = [NSString stringWithContentsOfFile:programName encoding:NSASCIIStringEncoding error:nil];
            if (!program) { NSLog(@"Failed to load program %@! Skipping.", programName); continue; }
            [[SIMASRuntime runtime] runFromString:program];
            [programPool release];
        }
    } else {
        [[SIMASRuntime runtime] runFromString:@"import /Users/xandergomez/Downloads/Tests/fibonacci.simas;"];
    }
    [pool release];
    [[SIMASRuntime runtime] release];
    return 0;
}
