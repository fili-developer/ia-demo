import { SQSClient, SendMessageCommand } from "@aws-sdk/client-sqs";

const { SQS_URL } = process.env;

const sqsClient = new SQSClient({});

export const handler = async (event) => {
  
  console.log('This is the event:', event);
  
  const body = typeof event.body === 'string' ? JSON.parse(event.body) : event.body;
  
  let response = {};
  
  try {
    
    const command = new SendMessageCommand({
      QueueUrl: SQS_URL,
      MessageBody: JSON.stringify(body)
    });
    
    let queueResponse = await sqsClient.send(command);
    
    
    console.log('Response: ', queueResponse);
    
    response = {
      statusCode : 204,
      headers: {
        "content-Type": "application/json"
      }
    };
  }
  catch (error) {
    
    console.log('Error: ', error);
    
    response = {
      statusCode: 500,
      body: JSON.stringify('Hello from Lambda!'),
    };
  }
  
  return response;
  
};
