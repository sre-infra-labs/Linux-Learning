# Split Video on disk into multiple videos under [Chapter(s)/][Lesson(s)]

Folder ->  /stale-storage/Study-Zone/Cloud & DevOps/AWS/FreeCodeCamp - AWS SysOps Administrator Associate (SOA-C02)
YouTube URL -> https://youtu.be/QN574SUEP2I
Video file in above folder (already downloaded) -> Prepare for the AWS SysOps Administrator Associate (SOA-C02) – Full Course to PASS the Exam [QN574SUEP2I].mkv
Output Naming -> chp_NN - Chapter_Name/lsnNNN - Lesson_Name.mkv
#Output Naming -> lsn_NN - Lesson_Name.mkv

Cut by stream copy (-c copy): each clip starts on the keyframe at or before the chapter/lesson start, so it may begin up to ~0.5 s early.
Video lsn number should always increase irrespective of chapter.

## Ignore below yt-dlp commands to download youtube video.
```bash
# Check available formats
yt-dlp --cookies-from-browser brave -F https://youtu.be/QN574SUEP2I

# How to choose Video + Audio format
    # Choose VIDEO based on RESOLUTION + FPS + VBR
    # Choose AUDIO with ACODEC = 'opus' and highest VBR
yt-dlp -f 137+251 https://youtu.be/QN574SUEP2I
```

# Video sections [Chapter(s)/][Lesson(s)]

00:00:00 Course Introduction
00:19:19 Exam Guide Breakdown
00:37:10 Amazon CloudWatch
07:31:41 AWS CloudTrail
08:40:01 Cloud Networking
10:00:49 Service Catalog
10:08:18 Amazon Route 53
11:37:36 Amazon EC2
13:36:59 Amazon Machine Images
14:06:47 EC2 Image Builder
15:33:19 AWS Systems Manager
16:07:38 SSM Parameter Store
16:13:00 AWS Secrets Manager
16:54:44 ELB
17:58:49 ASG
18:52:39 EBS
19:58:14 Storage Gateway
20:18:36 Amazon ElastiCache
21:03:15 Identity and Access Management
22:19:57 S3
40:27:15 Amazon S3 Glacier
41:51:34 AWS Snow Family
42:03:31 RDS
43:14:48 Amazon DynamoDB
43:45:03 AWS CloudFormation
46:29:01 Elastic Beanstalk Follow Along
47:47:09 AWS Config
47:57:33 AWS API
53:14:08 Amazon Virtual Private Cloud
61:52:02 CloudFront
62:26:32 SQS
63:27:30 SNS
64:08:23 EFS
64:33:18 FSx
64:44:29 Amazon Detective
64:52:37 AWS Batch
65:20:25 AWS Firewall Manager
65:26:37 AWS Transfer Family
66:44:09 OpenSearch Service
67:07:15 Security Hub
67:11:53 AWS Certificate Manager
67:30:27 AWS DataSync
67:39:08 AWS Directory Service
67:41:40 AWS Backup
67:57:48 AWS Global Accelerator
68:13:39 AWS Compute Optimizer 


