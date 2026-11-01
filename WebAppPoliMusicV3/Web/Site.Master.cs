using System;
using System.Configuration;
using System.Web;
using System.Web.UI;

namespace WebAppPoliMusicV3
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                LoadAuthenticatedUser();
            }
        }

        /// <summary>
        /// Shows the name and the photo of the user that is logged in.
        /// </summary>
        private void LoadAuthenticatedUser()
        {
            string strConnString = ConfigurationManager.ConnectionStrings["BDD_PoliMusicConnectionString"].ConnectionString;
            EntityLayer.PoliMusicV3.User user = UserSession.GetAuthenticatedUser(strConnString);
            string userName = UserSession.GetDisplayName(user);

            lblSiteUser.Text = HttpUtility.HtmlEncode(userName);
            lblSiteUser.ToolTip = "Sesión iniciada como " + userName;
            imgSiteUser.ImageUrl = UserSession.GetPhotoUrl(Page, user);
            imgSiteUser.AlternateText = userName;
        }
    }
}
