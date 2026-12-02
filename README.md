# deidre-public
Public repository to store and share code 

Before running the SQL code in this repo, upload the required database files to Google BigQuery and make sure the tables are available in the Sandbox dataset.
1. In Google Cloud Console, open BigQuery and select the correct project.
2. Create a dataset named Sandbox, or select it if it already exists.
3. Upload the database files and create a BigQuery table for each file. Check that each table has the correct schema and that its data loaded successfully.
4. Open the SQL file from this repository in the BigQuery query editor.
5. If needed, update the table references in the SQL to use your project and dataset, following this format: your-project-id.Sandbox.table_name.
6. Run the query and review the results.
