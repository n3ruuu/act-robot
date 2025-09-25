*** Settings ***
Library    SeleniumLibrary
Resource    ../Resources/App.resource
Variables    ../Variables/variables.py
Variables    ../Variables/customerpage.py


*** Keywords ***
Go To Customer Page
        Click Element    ${nav_btn_customers}
        Wait Until Element Is Visible    ${table_row}

*** Keywords ***
Create Customer
    [Arguments]    ${customer}
    Click Element    ${customers_btn_create}
    Wait Until Element Is Visible    ${customers_txt_firstname}

    # Split name safely
    ${full_name}    Set Variable    ${customer["name"]}
    ${first_name}   Evaluate    str("${full_name}".split(" ")[0])
    ${last_name}    Evaluate    str("${full_name}".split(" ")[-1])

    Input Text    ${customers_txt_firstname}    ${first_name}
    Input Text    ${customers_txt_lastname}     ${last_name}
    Input Text    ${customers_txt_email}        ${customer["email"]}

    # Address fields (combine street + suite)
    ${address}     Evaluate    str("${customer['address']['street']} ${customer['address']['suite']}")
    Input Text    ${customers_txt_address}      ${address}
    Input Text    ${customers_txt_city}         ${customer['address']['city']}
    Input Text    ${customers_txt_stateAbbr}    ${customer['address'].get('stateAbbr','NA')}
    Input Text    ${customers_txt_zipcode}      ${customer['address']['zipcode']}

    # Password fields (API doesn't provide, set default)
    Input Text    ${customers_txt_password}        Password123
    Input Text    ${customers_txt_confirm_password}    Password123

    Click Button    ${customers_btn_save}
    Wait Until Page Contains    Customer created


Verify Customer Is Added
    [Arguments]    ${customer}
    Go To Customer Page
#     Wait Until Element Is Not Visible    (${table_row})[1]//td//div[contains(@class,"MuiAvatar-colorDefault") and text() or]
#     Wait Until Element Is Visible    (${table_row})[1]//td//div[contains(@class,"MuiAvatar-colorDefault") and text()]
    Refresh Current Page
    ${fetched_name}    Get Text    ((${table_row})[1]//td)[2]
    IF    "\\n" in """${fetched_name}"""
        ${fetched_name}    Evaluate    """${fetched_name}""".replace("\\n","")[1:]
    END
    Should Be Equal As Strings    ${customer["name"].split(" ")[0]} ${customer["name"].split(" ")[1]}    ${fetched_name}


