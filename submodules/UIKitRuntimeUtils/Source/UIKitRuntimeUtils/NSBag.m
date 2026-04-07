#import "NSBag.h"

@interface NSBag ()
{
    NSInteger _nextKey;
    NSMutableArray *_items;
    NSMutableArray *_itemKeys;
}

@end

@implementation NSBag

- (instancetype)init
{
    self = [super init];
    if (self != nil)
    {
        _items = [[NSMutableArray alloc] init];
        _itemKeys = [[NSMutableArray alloc] init];
    }
    return self;
}

- (NSInteger)addItem:(id)item
{
    if (item == nil)
        return -1;

    @synchronized (self)
    {
        NSInteger key = _nextKey;
        [_items addObject:item];
        [_itemKeys addObject:@(key)];
        _nextKey++;
        return key;
    }
}

- (void)enumerateItems:(void (^)(id))block
{
    if (block == nil)
    {
        return;
    }

    NSArray *itemsSnapshot = nil;
    @synchronized (self)
    {
        itemsSnapshot = [_items copy];
    }

    for (id item in itemsSnapshot)
    {
        block(item);
    }
}

- (void)removeItem:(NSInteger)key
{
    @synchronized (self)
    {
        NSUInteger index = 0;
        for (NSNumber *itemKey in _itemKeys)
        {
            if ([itemKey integerValue] == key)
            {
                [_items removeObjectAtIndex:index];
                [_itemKeys removeObjectAtIndex:index];
                break;
            }
            index++;
        }
    }
}

@end
