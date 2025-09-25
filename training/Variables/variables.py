URL = "https://marmelab.com/react-admin-demo/"
USERNAME = "demo"
PASSWORD = "demo"

ALL_USERS = []
FIRST_5_USERS = []
LAST_5_USERS = []
TABLE_DATA = []

login_txt_username = '//input[@name="username"]'
login_txt_password = '//input[@name="password"]'
login_btn_submit = '//button[@type="submit"]'

dashboard_hdr = '//*[text()="Dashboard"]'
nav_btn_customers = '(//p[text()="Customers"])[2]' 
login_success_indicator = '(//p[text()="Customers"])[2]' 

table_row = '//table//tbody//tr'
btn_refresh = '//button[@aria-label="Refresh"]'
loading_icon = '//div[span[contains(@class, "MuiCircularProgress-root")]]'