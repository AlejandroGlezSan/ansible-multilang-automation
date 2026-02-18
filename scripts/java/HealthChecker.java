import java.net.HttpURLConnection;
import java.net.URL;

public class HealthChecker {
    public static void main(String[] args) {
        String[] urls = {"http://localhost:80", "http://localhost:443"};
        for (String url : urls) {
            try {
                HttpURLConnection conn = (HttpURLConnection) new URL(url).openConnection();
                conn.setRequestMethod("GET");
                int code = conn.getResponseCode();
                System.out.println(url + " -> " + code);
            } catch (Exception e) {
                System.out.println(url + " -> ERROR: " + e.getMessage());
            }
        }
    }
}