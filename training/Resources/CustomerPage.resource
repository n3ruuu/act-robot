*** Settings ***
Library    SeleniumLibrary
Resource    ../Resources/App.resource
Variables    ../Variables/variables.py
Variables    ../Variables/customerpage.py
Library    Collections

*** Keywords ***
Go To Customer Page
    Log To Console    Navigating to Customers page
    Click Element    ${nav_btn_customers}
    Wait Until Element Is Visible    ${table_row}    

Create Customer
    [Arguments]    ${customer}
    Click Element    ${customers_btn_create}
    Wait Until Element Is Visible    ${customers_txt_firstname}   

    ${first_name}    Set Variable    ${customer["name"].split(" ")[0]}
    ${last_name}     Set Variable    ${customer["name"].split(" ")[1]}

    Input Text    ${customers_txt_firstname}    ${first_name}
    Input Text    ${customers_txt_lastname}     ${last_name}
    Input Text    ${customers_txt_email}        ${customer["email"]}

    ${address}    Set Variable    ${customer["address"]["street"]} ${customer["address"]["suite"]}
    Input Text    ${customers_txt_address}      ${address}
    Input Text    ${customers_txt_city}         ${customer["address"]["city"]}
    Input Text    ${customers_txt_stateAbbr}    ${customer["address"]["stateAbbr"]}
    Input Text    ${customers_txt_zipcode}      ${customer["address"]["zipcode"]}

    ${password}   Set Variable    ${customer["password"]}
    Input Text    ${customers_txt_password}         ${password}
    Input Text    ${customers_txt_confirm_password}     ${password}
    
    Click Button    ${customers_btn_save}
    Wait Until Page Contains    Customer created    timeout=10s

Verify Customer Row Data
    [Arguments]    ${customer}
    # Wait for the table to refresh
    Go To Customer Page
    Wait Until Element Is Visible     (${table_row})[1]//td//div[contains(@class,"MuiAvatar-colorDefault") and text()] 
    Wait Until Element Is Visible     (${table_row})[1]//td//div[contains(@class,"MuiAvatar-colorDefault") and text()]
    
    ${fetched_name}    Get Text    (${table_row})[1]//td[2]
    IF    "\\n" in """${fetched_name}"""
        ${fetched_name}    Evaluate    """${fetched_name}""".replace("\\n","")[1:]
    END
    Should Be Equal As Strings    ${customer["name"].split(" ")[0]} ${customer["name"].split(" ")[1]}    ${fetched_name}