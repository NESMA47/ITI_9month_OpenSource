from odoo import models, fields

class HmsLogHistory(models.Model):
    _name = 'hms.log.history'
    _description = 'Patient Log History'

    patient_id  = fields.Many2one('hms.patient', string='Patient', ondelete='cascade')
    description = fields.Text(string='Description', required=True)
    
    create_uid  = fields.Many2one('res.users', string='Created By', readonly=True)
    create_date = fields.Datetime(string='Date', readonly=True)