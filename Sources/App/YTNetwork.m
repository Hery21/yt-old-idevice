#import "YTNetwork.h"

#import "YTInnerTube.h"
#import "YTVideoPage.h"

static void Send(NSURLRequest *request, BOOL anyAnswer, void (^completion)(NSData *data, NSError *error)) {
    void (^handler)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *response, NSError *error) {
        NSInteger status = [(NSHTTPURLResponse *)response statusCode];
        if (!error && !anyAnswer && status != 200) {
            NSString *description = [NSString stringWithFormat:@"%@ answered HTTP %ld", request.URL.host, (long)status];
            error = [NSError errorWithDomain:YTInnerTubeErrorDomain
                                        code:status
                                    userInfo:@{ NSLocalizedDescriptionKey : description }];
        }
        dispatch_async(dispatch_get_main_queue(), ^{ completion(error ? nil : data, error); });
    };
    [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:handler] resume];
}

void YTSend(NSURLRequest *request, void (^completion)(NSData *data, NSError *error)) {
    Send(request, NO, completion);
}

void YTSendForAnyAnswer(NSURLRequest *request, void (^completion)(NSData *data, NSError *error)) {
    Send(request, YES, completion);
}

void YTLoadVideoPage(NSURLRequest *request, void (^completion)(YTVideoPage *page, NSError *error)) {
    YTSend(request, ^(NSData *data, NSError *error) {
        if (!data) return completion(nil, error);
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
            NSError *pageError = nil;
            YTVideoPage *page = YTVideoPageFromReply(data, &pageError);
            dispatch_async(dispatch_get_main_queue(), ^{ completion(page, pageError); });
        });
    });
}
