//
//  SIMASBlock.h
//  simas_runtime
//
//  Created by Xander Gomez on 11/20/26.
//  Copyright © 2026 Xander Gomez. All rights reserved.
//
//  Sweet berries ready for two, ghosts are no different than you
//  Ghosts are now waiting for you, are you?
//  Sweet berries ready for two, ghosts are no different than you
//  Ghosts are now waiting for you, are you dreaming?
//
//  Dreaming the night
//  Dreaming alright
//
//  Do we, do we know
//  When we fly?
//  When we, when we go
//  Do we die?
//
//  question!

#import <Foundation/Foundation.h>
#import "SIMASRuntime.h"

@interface SIMASBlock : NSObject {
    NSMutableDictionary *labels;
    NSMutableDictionary *childNodes; // indexed by NSNumber
    NSRange location;
    SIMASBlock *parentNode; // ouuuuh SHIT is this a tree!?
    NSMutableIndexSet *associatedFrames;
    int depth;
}

+ (SIMASBlock*)processBlocksForRange:(NSRange)range inInstructions:(NSArray *)instructions exception:(SIMASException**)ex; // supply nil to the third arg
+ (id)blockWithLocation:(NSRange)location;
+ (NSString*)identifier; // fun
+ (int)argumentMin;
+ (int)argumentMax;
+ (SIMASArgumentClassifier*)argClassifiers; // override with static const array of things
+ (BOOL)canBeNested;
// please note that if you're whitelisting/blacklisting by getting an object, it must go through (the runtime)->operations->object for key: a prefix->object for key: the operation you want to put on a list
+ (NSMutableSet*)whitelist; // list of instructions ALLOWED to run in this block, or nil
+ (NSMutableSet*)blacklist; // list of instructions DISallowed from running in this block, or nil
+ (NSMutableSet*)initWhitelistData; // this is where you'd set your WHITELIST's data. called on allocation of whitelist. by default returns nil
+ (NSMutableSet*)initBlacklistData; // this is where you'd set your BLACKLIST's data. called on allocation of blacklist. by default returns an autoreleased dict with "ret" as a blacklisted one.
- (NSNumber*)programCounterForLabel:(NSString*)label;
- (void)enter;
- (void)preprocessLabels:(NSMutableArray*)instructions;
- (void)reg:(NSArray*)args withException:(SIMASException**)ex;
- (void)addNode:(SIMASBlock*)node;
- (SIMASBlock*)findNode:(int)pc;
- (SIMASBlock*)parent;
- (void)doThings:(NSArray*)args;
- (void)addVariable:(SIMASVariable*)var forName:(NSString*)name;
- (SIMASVariable*)getVar:(NSString*)name;
- (id)getStruct:(NSString*)name;
- (void)deleteVariable:(NSString*)name;
- (void)end;
- (void)cleanUp; // called to clean up after execution of a block OR when a block is jumped out of
- (void)removeFromStack;
@end

@interface SIMASBlockGeneric : SIMASBlock
@end

@interface SIMASStruct : SIMASBlock {
    NSArray *instructions;
    NSString *name;
}
+ (void)spawn:(NSArray*)args;
+ (SIMASStruct*)findStruct:(NSString*)name;
@end

@interface SIMASStackFrame : NSObject {
@public
    SIMASBlock *block;
    NSMutableDictionary *variables;
    NSMutableDictionary *instances;
    NSMutableDictionary *otherData;
}
+ (id)stackFrame:(SIMASBlock*)block;
- (id)getVar:(NSString*)name;
- (id)getInstance:(NSString*)name;
@end
