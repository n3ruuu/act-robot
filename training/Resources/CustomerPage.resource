*** Settings ***
Library    SeleniumLibrary
Resource    ../Resources/App.resource
Variables    ../Variables/variables.py
Variables    ../Variables/customerpage.py
Library    Collections


*** Keywords ***
Go To Customer Page
    Log To Console    hello
    Click Element    ${nav_btn_customers}
    Wait Until Element Is Visible    ${table_row}

Create Customer
    [Arguments]    ${customer}
    Click Element    ${customers_btn_create}
    Wait Until Element Is Visible    ${customers_txt_firstname}
    ${first_name}   Evaluate    str("${full_name}".split(" ")[0])
    ${last_name}    Evaluate    str("${full_name}".split(" ")[1])
    Input Text    ${customers_txt_firstname}    ${first_name}
    Input Text    ${customers_txt_lastname}     ${last_name}
    Input Text    ${customers_txt_email}        ${customer["email"]}
    ${address}     Evaluate    str("${customer['address']['street']} ${customer['address']['suite']}")
    Input Text    ${customers_txt_address}      ${address}
    Input Text    ${customers_txt_city}         ${customer['address']['city']}
    Input Text    ${customers_txt_stateAbbr}    ${customer['address'].get('stateAbbr','NA')}
    Input Text    ${customers_txt_zipcode}      ${customer['address']['zipcode']}

    # Password fields
    Input Text    ${customers_txt_password}        Password123
    Input Text    ${customers_txt_confirm_password}    Password123
    
    # 3. Save and wait for notification
    Click Button    ${customers_btn_save}
    Wait Until Page Contains    Customer created

Update Customer
    [Arguments]    ${customer}    ${row_index}
    # Click the edit button for the specified row
    Click Element    (${table_row})[${row_index}]//a[@aria-label="Edit"]
    Wait Until Element Is Visible    ${customers_txt_firstname}
    
    Sleep    1s    # 👈 PAUSE: See the edit form open
    
    # Split name safely
    ${full_name}    Set Variable    ${customer["name"]}
    ${first_name}   Evaluate    str("${full_name}".split(" ")[0])
    ${last_name}    Evaluate    str("${full_name}".split(" ")[-1])

    # Clear and Input new data
    Clear Element Text    ${customers_txt_firstname}
    Input Text    ${customers_txt_firstname}    ${first_name}
    
    Clear Element Text    ${customers_txt_lastname}
    Input Text    ${customers_txt_lastname}     ${last_name}
    
    Clear Element Text    ${customers_txt_email}
    Input Text    ${customers_txt_email}        ${customer["email"]}

    # Address fields (combine street + suite)
    ${address}     Evaluate    str("${customer['address']['street']} ${customer['address']['suite']}")
    Clear Element Text    ${customers_txt_address}
    Input Text    ${customers_txt_address}      ${address}
    
    Clear Element Text    ${customers_txt_city}
    Input Text    ${customers_txt_city}         ${customer['address']['city']}
    
    Clear Element Text    ${customers_txt_stateAbbr}
    Input Text    ${customers_txt_stateAbbr}    ${customer['address'].get('stateAbbr','NA')}
    
    Clear Element Text    ${customers_txt_zipcode}
    Input Text    ${customers_txt_zipcode}      ${customer['address']['zipcode']}
    
    Click Button    ${customers_btn_save}
    Wait Until Page Contains    Customer updated
    Sleep    1s    # Wait for table update

Verify Customer Row Data
    [Arguments]    ${customer}    ${row_index}
    ${full_expected_name}    Set Variable    ${customer["name"]}
    ${expected_email}        Set Variable    ${customer["email"]}
    ${expected_city}         Set Variable    ${customer['address']['city']}
    
    # Table columns (assuming structure): 1: Avatar, 2: Name, 3: Email, 4: Address/City/Zip, 5: Last Seen, 6: Orders
    
    # Column 2: Name
    ${fetched_name}    Get Text    ((${table_row})[${row_index}]//td)[2]
    # Handle the name format (Firstname \n Lastname)
    ${table_name}    Evaluate    """${fetched_name}""".replace('\n', ' ').strip()
    
    # Verification
    Should Contain    ${table_name}    ${full_expected_name}    # Check if full name is present
    Log    Name verification: Expected: ${full_expected_name}, Actual: ${table_name}
    
    # Column 3: Email
    ${fetched_email}    Get Text    ((${table_row})[${row_index}]//td)[3]
    Should Be Equal As Strings    ${expected_email}    ${fetched_email}
    Log    Email verification: Expected: ${expected_email}, Actual: ${fetched_email}

    # Column 4: Address/City/Zip (Will verify City as a part of other details)
    ${fetched_city_info}    Get Text    ((${table_row})[${row_index}]//td)[4]
    Should Contain    ${fetched_city_info}    ${expected_city}    # Verify City is displayed
    Log    Other details verification: City ${expected_city} is contained in ${fetched_city_info}

Add And Verify Multiple Customers
    [Arguments]    @{customers_list}
    Log To Console    ${customers_list}
    ${count}    Set Variable    0
    
    FOR    ${user}    IN    @{customers_list}
        ${name_to_log}    Set Variable    ${user['name']}
        
        Log To Console    \n--- Adding User ${count + 1}: ${name_to_log} ---
        
        Create Customer    ${user} # Creates the user, which appears in Row 1
        
        # 1. VERIFY NEWEST ENTRY (always Row 1)
        Verify Customer Row Data    ${user}    1
        Log To Console    Verification PASSED: Newest user (${name_to_log}) found in Row 1.
        
        # Optional: Add back the sleep you removed for visual confirmation
        Sleep    2s 
        
        # 2. Increment the counter
        ${count}    Evaluate    ${count} + 1
        
        # 3. VERIFY PREVIOUS ENTRIES (Optional, but good for stability)
        # This is complex and usually handled in a separate step (like TASK 2).
        
    END

Verify Customers Displayed In Table
    [Arguments]    @{customers_list}    ${start_row_index}
    Go To Customer Page    # Refresh the page to ensure the table state is correct
    
    Sleep    2s    # 👈 PAUSE: See the fresh table before verification loop starts
    
    ${current_index}    Set Variable    0
    FOR    ${user}    IN    @{customers_list}
        ${row_index}    Evaluate    ${current_index} + ${start_row_index}
        
        ${name_to_log}    Set Variable    ${user['name']}
        Log To Console    Verifying User ${name_to_log} in row ${row_index}
        
        Verify Customer Row Data    ${user}    ${row_index}
        Sleep    1s    # 👈 PAUSE: Brief pause after each row verification
        ${current_index}    Evaluate    ${current_index} + 1 
    END

Get All Customer Table Data
    [Documentation]    Reads all available data from the customer table rows.
    ${row_count}    Get Element Count    ${table_row}
    @{all_customers_data}    Create List
    
    FOR    ${i}    IN RANGE    1    ${row_count}+1
        ${row_data}    Create Dictionary
        
        # Name (Column 2)
        ${fetched_name}    Get Text    ((${table_row})[${i}]//td)[2]
        ${table_name}    Evaluate    """${fetched_name}""".replace('\n', ' ').strip()
        Set To Dictionary    ${row_data}    Name    ${table_name}
        
        # Email (Column 3)
        ${fetched_email}    Get Text    ((${table_row})[${i}]//td)[3]
        Set To Dictionary    ${row_data}    Email    ${fetched_email}
        
        # Last Seen (Column 5) - Assuming this column exists based on Task 4
        ${fetched_last_seen}    Get Text    ((${table_row})[${i}]//td)[5]
        Set To Dictionary    ${row_data}    Last seen    ${fetched_last_seen}
        
        # Orders (Column 6) - Assuming this column exists based on Task 4
        ${fetched_orders}    Get Text    ((${table_row})[${i}]//td)[6]
        Set To Dictionary    ${row_data}    Orders    ${fetched_orders}
        
        Append To List    @{all_customers_data}    ${row_data}
    END
    

Log All Table Data
    [Arguments]    @{table_data}
    
    ${current_index}    Set Variable    0
    FOR    ${user_data}    IN    @{table_data}
        IF    ${current_index} >= 10    BREAK    # Log only the first 10 added customers
        
        ${name}    Set Variable    ${user_data['Name']}
        ${orders}    Set Variable    ${user_data['Orders']}
        
        Log To Console    \n====== User ${current_index+1} ======
        Log To Console    Name: ${name}
        Log To Console    Last seen: ${user_data["Last seen"]}
        Log To Console    Orders: ${orders}
        Log To Console    Email: ${user_data.Email}
        Log To Console    Total Spent: $${user_data["Total Spent"]}
        
        ${current_index}    Evaluate    ${current_index} + 1 
    END