{
    'name': 'Hospital Management System',
    'version': '1.0',
    'category': 'Healthcare',
    'summary': 'Manage hospital patients',
    'depends': ['base'],
    'sequence': 1,      
    'data': [
        'views/patient_views.xml',
        'views/menus.xml',
    ],
    'installable': True,
    'application': True,
}