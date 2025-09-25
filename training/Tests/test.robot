*** Settings ***
Resource    ../Resources/App.resource
Resource    ../Resources/CustomerPage.resource
Library     Collections

Suite Setup    Launch Browser And Login
Test Teardown  Capture Page Screenshot

*** Variables ***
${URL}        https://marmelab.com/react-admin-demo/
${USERNAME}   demo
${PASSWORD}   demo
${MINIMUM_SPENDING_THRESHOLD}    3500

# Global variables to store data across test cases
@{ALL_USERS}
@{FIRST_5_USERS}
@{LAST_5_USERS}
@{TABLE_DATA}

# In test.robot

*** Test Cases ***
TASK_1: ADD FIRST 5 USERS
    [Documentation]    Fetches user data and adds the first 5 users as new customers.
    Set Global User Data
    Go To Customer Page
    Add And Verify Multiple Customers    @{FIRST_5_USERS}

tsak...
    Run Keyword If    len(${FIRST_5_USERS}) == 0    Set Global User Data
    Verify Customers Displayed In Table    @{FIRST_5_USERS}    1
    Log To Console    TASK 2: PASS - 5 newly added customers appear correctly in rows 1-5.

TASK_3: ADD LAST 5 USERS (Proxy for Update)
    [Documentation]    Adds users 6-10 to the table and verifies they appear correctly in rows 6-10.
    Run Keyword If    len(${LAST_5_USERS}) == 0    Set Global User Data
    
    # 1. Add users 6-10
    Go To Customer Page
    Add And Verify Multiple Customers    @{LAST_5_USERS}
    
    # 2. Verify users 6-10 are correctly placed starting from row 6
    Verify Customers Displayed In Table    @{LAST_5_USERS}    6
    Log To Console    TASK 3: PASS - Users 6-10 added and verified in rows 6-10.

TASK_4: LOG TABLE DATA
    [Documentation]    Reads and prints the data for the first 10 customers in the specified format.
    Run Keyword If    len(${ALL_USERS}) == 0    Set Global User Data
    
    Go To Customer Page
    
    # Get table data (actual content)
    @{TABLE_DATA_LOCAL}    Get All Customer Table Data
    
    # Merge API data (for spending) with table data (for display fields)
    FOR    ${index}    ${user}    IN ENUMERATE    @{ALL_USERS}
        IF    ${index} < ${10}
            # ${user} is a dictionary returned by CustomLibrary.py, use bracket notation.
            Set To Dictionary    ${TABLE_DATA_LOCAL}[${index}]    Total Spent    ${user['total_spent']}
        END
    END
    
    # Log data using the dedicated keyword
    Log All Table Data    @{TABLE_DATA_LOCAL}
    
    Set Global Variable    @{TABLE_DATA}    @{TABLE_DATA_LOCAL}
    Log To Console    TASK 4: PASS - Table data logged for the first 10 users.

TASK_5: ANALYZE USER SPENDING
    [Documentation]    Analyzes the total spent amount for all users and validates against a threshold.
    
    # Fallback/Prerequisite check for data
    Run Keyword If    len(${TABLE_DATA}) == 0    Set Global User Data
    Run Keyword If    len(${TABLE_DATA}) == 0    Set Variable    ${data_to_analyze}    ${ALL_USERS}
    Run Keyword If    len(${TABLE_DATA}) > 0    Set Variable    ${data_to_analyze}    ${TABLE_DATA}
    
    # Analyze spending
    Analyze User Spending    ${data_to_analyze}    ${MINIMUM_SPENDING_THRESHOLD}
    
    Log To Console    TASK 5: PASS - Spending analysis complete.

*** Keywords ***
Launch Browser And Login
    Launch Browser
    Login User

Set Global User Data
    [Documentation]    Fetches user data and sets global list variables for all test cases.
    @{FIRST_5_USERS}    Get First Five Users
    Log To Console    ${FIRST_5_USERS}
    # Check if the list is empty (for debugging)
    Run Keyword If    len(${FIRST_5_USERS}) == 0    Fail    API did not return any users.
    
    # Conversion of Python dicts to Robot dicts
    @{CONVERTED_USERS}    Create List
    FOR    ${user_dict}    IN    @{FIRST_5_USERS}
        &{new_user}    Create Dictionary    &{user_dict}
        Append To List    @{CONVERTED_USERS}    ${new_user} 
    END
    
    # Use the converted list for all global variables
    Set Global Variable    @{ALL_USERS}    @{CONVERTED_USERS}
    
    # CORRECT SLICING: Get first 5 users (indices 0, 1, 2, 3, 4)
    @{F5}    Get Slice From List    ${ALL_USERS}    0    5
    Set Global Variable    @{FIRST_5_USERS}    @{F5}
    
    # CORRECT SLICING: Get next 5 users (indices 5, 6, 7, 8, 9)
    @{L5}    Get Slice From List    ${ALL_USERS}    5    10
    Set Global Variable    @{LAST_5_USERS}    @{L5}


Analyze User Spending
    [Arguments]    @{customers_data}    ${min_threshold}
    ${total_spending}    Set Variable    ${0}
    
    Log To Console    \nDisplay Users with Spending:
    
    # FIX: Use standard FOR loop
    FOR    ${customer}    IN    @{customers_data}
        # Check for both 'Total Spent' (from Task 4 output) and 'total_spent' (from API fallback)
        ${spent_key}    Set Variable If    "Total Spent" in ${customer}.keys()    Total Spent    total_spent
        ${spent}    Convert To Integer    ${customer["${spent_key}"]}
        
        IF    ${spent} > 0
            ${name_to_log}    Set Variable    ${customer['Name']}
            Log To Console    ${name_to_log}: $${spent}
            ${total_spending}    Evaluate    ${total_spending} + ${spent}
        END
    END
    
    Log To Console    ""
    Log To Console    =========================
    Log To Console    Total Customer Spending: $${total_spending}
    Log To Console    =========================
    
    # Validate Total Spending
    ${min_threshold_int}    Convert To Integer    ${min_threshold}
    IF    ${total_spending} < ${min_threshold_int}
        Log To Console    FAIL: Total spending ($${total_spending}) is below minimum threshold ($${min_threshold})
        Fail    Total spending is below minimum threshold
    ELSE
        Log To Console    PASS: Total spending ($${total_spending}) meets minimum threshold ($${min_threshold})
    END