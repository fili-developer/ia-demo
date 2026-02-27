import { SQSClient, ChangeMessageVisibilityCommand } from "@aws-sdk/client-sqs";
import { DynamoDBClient} from "@aws-sdk/client-dynamodb";
import { PutCommand, DynamoDBDocumentClient } from "@aws-sdk/lib-dynamodb";

const { TABLE_NAME } = process.env;

const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

export const handler = async (event) => {

  let response = {};
  
  console.log('This is the event:', event);
  
  //Insert record.
  const obj = JSON.parse(event.Records[0].body);
    
  const command = new PutCommand({
      TableName: TABLE_NAME,
      Item: {
        id: obj.id,
        attribute_1: obj.attribute_1
      }
  });
    
  response = await docClient.send(command);

  console.log('Response: ', response);
  
  return response;
  
};
