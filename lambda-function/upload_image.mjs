import { S3Client, PutObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

const REGION = "eu-north-1";
const BUCKET = "s3-store-asl-terraform-577";

const s3 = new S3Client({ region: REGION });

export const handler = async (event) => {
  const body = JSON.parse(event.body || "{}");
  const { fileName, contentType } = body;

  if (!fileName || !contentType?.startsWith("image/")) {
    return {
      statusCode: 400,
      body: JSON.stringify({ message: "Invalid image payload" }),
    };
  }

  const key = `uploads/${Date.now()}-${fileName}`;

  const command = new PutObjectCommand({
    Bucket: BUCKET,
    Key: key,
    ContentType: contentType,
  });

  const uploadUrl = await getSignedUrl(s3, command, { expiresIn: 60 });

  return {
    statusCode: 200,
    body: JSON.stringify({ uploadUrl, key, region: REGION, bucket: BUCKET }),
  };
};