import java.sql.*;

public class PgTest {
    public static void main(String[] args) {
        try {
            Class.forName("org.postgresql.Driver");
            String[] urls = new String[] {
                "jdbc:postgresql://localhost:5432/gestionsalle?sslmode=disable",
                "jdbc:postgresql://127.0.0.1:5432/gestionsalle?sslmode=disable",
                "jdbc:postgresql://[::1]:5432/gestionsalle?sslmode=disable"
            };
            Connection c = null;
            for (String url : urls) {
                try {
                    System.out.println("Trying: " + url);
                    c = DriverManager.getConnection(url, "postgres", "");
                    System.out.println("Connected using: " + url);
                    break;
                } catch (Exception ex) {
                    System.out.println("Failed: " + ex.getMessage());
                }
            }
            System.out.println("Connected: " + (c != null));
            if (c != null) {
                try (Statement s = c.createStatement(); ResultSet r = s.executeQuery("SELECT 1")) {
                    while (r.next()) System.out.println("Result: " + r.getInt(1));
                }
                c.close();
            }
        } catch (Exception e) {
            e.printStackTrace();
            System.exit(1);
        }
    }
}
