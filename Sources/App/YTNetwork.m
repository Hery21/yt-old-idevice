#import "YTNetwork.h"

#import "YTInnerTube.h"

void YTSend(NSURLRequest *request, void (^completion)(NSData *data, NSError *error)) {
    void (^handler)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *response, NSError *error) {
        NSInteger status = [(NSHTTPURLResponse *)response statusCode];
        if (!error && status != 200) {
            NSString *description = [NSString stringWithFormat:@"%@ answered HTTP %ld", request.URL.host, (long)status];
            error = [NSError errorWithDomain:YTInnerTubeErrorDomain
                                        code:status
                                    userInfo:@{ NSLocalizedDescriptionKey : description }];
        }
        dispatch_async(dispatch_get_main_queue(), ^{ completion(error ? nil : data, error); });
    };
    [[[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:handler] resume];
}
