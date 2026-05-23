from odoo import models, fields, api
from odoo.exceptions import ValidationError
from datetime import date

class HmsPatient(models.Model):
    _name = 'hms.patient'
    _description = 'Hospital Patient'

    first_name     = fields.Char(string='First Name', required=True)
    last_name      = fields.Char(string='Last Name',  required=True)
    birth_date     = fields.Date(string='Birth Date')
    history        = fields.Html(string='History')
    cr_ratio       = fields.Float(string='CR Ratio')
    blood_type     = fields.Selection([
        ('A+','A+'),('A-','A-'),
        ('B+','B+'),('B-','B-'),
        ('O+','O+'),('O-','O-'),
        ('AB+','AB+'),('AB-','AB-'),
    ], string='Blood Type')
    pcr            = fields.Boolean(string='PCR')
    image          = fields.Image(string='Image')
    address        = fields.Text(string='Address')
    age            = fields.Integer(string='Age', compute='_compute_age', store=True)

    state          = fields.Selection([
        ('undetermined', 'Undetermined'),
        ('good',         'Good'),
        ('fair',         'Fair'),
        ('serious',      'Serious'),
    ], string='State', default='undetermined')

    department_id  = fields.Many2one('hms.department', string='Department',
                                      domain="[('is_opened', '=', True)]")
    capacity       = fields.Integer(related='department_id.capacity',
                                     string='Department Capacity', readonly=True)
    
    doctor_ids     = fields.Many2many('hms.doctors', string='Doctors')
    log_history_ids = fields.One2many('hms.log.history', 'patient_id', string='Log History')

    @api.depends('birth_date')
    def _compute_age(self):
        for rec in self:
            if rec.birth_date:
                rec.age = (date.today() - rec.birth_date).days
            else:
                rec.age = 0

    @api.onchange('age')
    def _onchange_age(self):
        if self.age and self.age < 30:
            self.pcr = True
            return {
                'warning': {
                    'title': 'PCR Checked',
                    'message': 'PCR has been automatically checked because age is less than 30!',
                }
            }

    @api.model_create_multi
    def create(self, vals_list):
        for vals in vals_list:
            if vals.get('pcr') and not vals.get('cr_ratio'):
                raise ValidationError('CR Ratio is mandatory when PCR is checked!')
        return super(HmsPatient, self).create(vals_list)

    def write(self, vals):
        for rec in self:
            current_pcr = vals.get('pcr', rec.pcr)
            current_cr_ratio = vals.get('cr_ratio', rec.cr_ratio)
            
            if current_pcr and not current_cr_ratio:
                raise ValidationError('CR Ratio is mandatory when PCR is checked!')

            if 'state' in vals:
                old_state = dict(self._fields['state'].selection).get(rec.state)
                new_state = dict(self._fields['state'].selection).get(vals['state'])
                
                self.env['hms.log.history'].create({
                    'patient_id': rec.id,
                    'description': f'State changed from {old_state} to {new_state}',
                })
                
        return super(HmsPatient, self).write(vals)