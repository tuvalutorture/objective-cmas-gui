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
    int depth;
}

+ (SIMASBlock*)processBlocksForRange:(NSRange)range inInstructions:(NSArray *)instructions exception:(SIMASException**)ex depth:(int)depth; // supply nil to the third arg
+ (id)blockWithLocation:(NSRange)location;
+ (NSString*)identifier; // fun
+ (int)argumentMin;
+ (int)argumentMax;
+ (SIMASArgumentClassifier*)argClassifiers; // override with static const array of things
+ (BOOL)canBeNested;
// please note that if you're whitelisting/blacklisting by getting an object, it must go through (the runtime)->operations->object for key: a prefix->object for key: the operation you want to put on a list
+ (BOOL)usesWhitelist; // NO by default. if yes, it will ONLY allow instructions from your whitelist. if no, it will allow all instructions (except those in the blacklist, if enabled)
+ (BOOL)usesBlacklist; // YES by default, used to disable instructions like ret from running in non-function instructions.
+ (NSMutableSet*)whitelist; // list of instructions ALLOWED to run in this block
+ (NSMutableSet*)blacklist; // list of instructions DISallowed from running in this block
+ (void)initWhitelistData; // this is where you'd set your WHITELIST's data. called on allocation of whitelist
+ (void)initBlacklistData; // this is where you'd set your BLACKLIST's data. called on allocation of blacklist
- (NSNumber*)programCounterForLabel:(NSString*)label;
- (void)enter;
- (void)preprocessLabels:(NSMutableArray*)instructions;
- (void)reg:(NSArray*)args withException:(SIMASException**)ex;
- (void)addNode:(SIMASBlock*)node;
- (SIMASBlock*)findNode:(int)pc;
- (SIMASBlock*)parent;
- (void)doThings:(NSArray*)args;
- (void)end;
- (void)removeFromStack;
- (int)depth;
- (SIMASBlock*)block;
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
    NSMutableDictionary *variables;
    NSMutableDictionary *instances;
    NSMutableDictionary *info;
    SIMASBlock *block;
    id parent;
}
+ (id)stackFrame:(SIMASBlock*)block;
+ (id)makeStack;
+ (void)makeOnly;
+ (BOOL)unwindUntilBlock:(SIMASBlock*)target;
- (void)addVariable:(id)variable forName:(NSString*)name;
- (void)addInstance:(id)instance forName:(NSString*)name;
- (id)variableForName:(NSString*)name;
- (id)instanceForName:(NSString*)name;
- (void)deleteVariable:(NSString*)name;
- (void)addToStack;
- (id)parent;
- (SIMASBlock*)block;
@end
