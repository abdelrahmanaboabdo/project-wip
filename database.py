
import pyodbc


def get_connection():

    connection_string = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    r"SERVER=.\SQLEXPRESS;"
    "DATABASE=ReliefLinkDB;"
    "Trusted_Connection=yes;"
    "Encrypt=yes;"
    "TrustServerCertificate=yes;"
   )

    connection = pyodbc.connect(connection_string, timeout=5)

    return connection


# Test the database connection
if __name__ == "__main__":

    try:
        connection = get_connection()

        cursor = connection.cursor()

        cursor.execute("SELECT DB_NAME(), COUNT(*) FROM DONOR")

        result = cursor.fetchone()

        print("Connected successfully!")
        print("Database:", result[0])
        print("Number of donors:", result[1])

        cursor.close()
        connection.close()

    except pyodbc.Error as error:
        print("Database connection failed!")
        print(error)    