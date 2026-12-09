# Split Video on disk into multiple videos under [Chapter(s)/][Lesson(s)]

Folder ->  /stale-storage/Study-Zone/Cloud & DevOps/AWS/FreeCodeCamp - AWS CloudOps Engineer Associate (SOA-C03)
YouTube URL -> https://youtu.be/5JTBS09e7ew
Video file in above folder (already downloaded) -> AWS CloudOps Engineer Associate (SOA-C03) Certification Course – Pass the Exam! [5JTBS09e7ew].mp4
Output Naming -> chp_NN - Chapter_Name/lsnNNN - Lesson_Name.mkv
#Output Naming -> lsn_NN - Lesson_Name.mkv

Cut by stream copy (-c copy): each clip starts on the keyframe at or before the chapter/lesson start, so it may begin up to ~0.5 s early.
Video lsn number should always increase irrespective of chapter.

## Ignore below yt-dlp commands to download youtube video.
```bash
# Check available formats
yt-dlp --cookies-from-browser brave -F https://youtu.be/5JTBS09e7ew

# How to choose Video + Audio format
    # Choose VIDEO based on RESOLUTION + FPS + VBR
    # Choose AUDIO with ACODEC = 'opus' and highest VBR
yt-dlp -f 399+140 https://youtu.be/5JTBS09e7ew
```

# Video sections [Chapter(s)/][Lesson(s)]

00:00:00 Introduction
00:34:39 Amazon EC2
02:34:03 Amazon Machine Images AMIs
03:03:51 EC2 Image Builder
04:30:21 EBS
05:16:03 RDS
06:27:19 Amazon DynamoDB
06:57:35 Amazon ElastiCache
07:42:14 S3
25:48:05 Amazon S3 Glacier
26:12:24 EFS
26:37:17 FSx
26:48:28 Storage Gateway
27:08:51 Cloud Networking
28:29:36 Amazon VPC
37:07:30 Amazon Route 53
38:36:48 CloudFront
39:11:18 AWS Global Accelerator
39:27:09 ELB
40:31:14 ASG
41:25:03 Identity and Access Management IAM
42:41:46 AWS Systems Manager
44:03:12 Amazon CloudWatch
50:57:43 AWS CloudTrail
52:06:03 AWS Config
52:16:28 Security Hub
52:21:05 AWS Certificate Manager
52:39:39 AWS API
57:56:14 AWS CloudFormation
60:40:12 Elastic Beanstalk Follow Along
61:58:19 SQS
62:59:16 SNS
63:40:12 Service Catalog
63:47:40 OpenSearch Service
64:10:48 AWS Firewall Manager
64:17:18 Amazon Detective
64:25:26 AWS Batch
64:53:15 AWS Transfer Family
66:10:28 AWS Directory Service
66:12:59 AWS Backup
66:29:07 AWS Compute Optimizer
66:39:30 AWS Snow Family


