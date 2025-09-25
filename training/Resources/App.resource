*** Settings ***
Library    SeleniumLibrary
Library    RequestsLibrary
Library    ../Library/CustomLibrary.py
Variables    ../Variables/variables.py

*** Variables ***
${URL}
${API_URL}
${USERNAME}
${LIST_1}
${DICT_1}
${PASSWORD}

*** Keywords ***
Launch Browser
    [Arguments]    ${url}=${URL}
    ${options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys, selenium.webdriver
    Call Method    ${options}    add_argument    --disable-popup-blocking
    Call Method    ${options}    add_argument    --disable-notifications
    Call Method    ${options}    add_argument    --disable-save-password-bubble
    Call Method    ${options}    add_argument    --start-maximized
    Call Method    ${options}    add_argument    --disable-password-manager-reauthentication
    
    ${prefs}=    Create Dictionary    credentials_enable_service=False    profile.password_manager_enabled=False    profile.default_content_setting_values.notifications=2
    Call Method    ${options}    add_experimental_option    prefs    ${prefs}
    Open Browser    ${url}    chrome    options=${options}

    Wait Until Keyword SUcceeds    5x    .5s    Wait Until Element Is Visible    ${login_txt_username}

Login User
    [Arguments]    ${username}=${USERNAME}    ${password}=${PASSWORD}
    Input Text    ${login_txt_username}    ${username}
    Input Text    ${login_txt_password}    ${password}
    Click Button    //*[@id="root"]/div/div/form/div/button
    Wait Until Element Is Not Visible    ${loading_icon}    timeout=15s
    Wait Until Element Is Visible    ${nav_btn_customers}    timeout=15s

Refresh Current Page
    Click Button    ${btn_refresh}
    Wait Until Element Is Visible    ${loading_icon}
    Wait Until Element Is Not Visible    ${loading_icon}
    Log To Console    ${URL}
    Log To Console    ${USERNAME}
    Log To Console    ${LIST_1}
    Log To Console    ${DICT_1}

Try for loops
    FOR    ${i}    IN    @{LIST_1}
        Log To Console    ${i}
    END

    FOR    ${i}    IN RANGE    0    2
        Log To Console    ${LIST_1[${i}]}
    END

    FOR    ${i}    IN    @{DICT_1.keys()}
        Log To Console    ${DICT_1["${i}"]}
    END