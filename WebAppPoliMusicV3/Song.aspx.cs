using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace WebAppPoliMusicV3
{
    /// <summary>
    /// Song catalog page. Reads the TBL_SONG table through the BLL and plays
    /// the mp3 files stored in the song folder.
    /// </summary>
    public partial class Song : System.Web.UI.Page
    {
        private string strConnString = ConfigurationManager.ConnectionStrings["BDD_PoliMusicConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Page.IsPostBack)
            {
                LoadAuthenticatedUser();
                LoadSongs();
            }
        }

        /// <summary>
        /// Shows the name of the user that is logged in.
        /// </summary>
        private void LoadAuthenticatedUser()
        {
            EntityLayer.PoliMusicV3.User user = UserSession.GetAuthenticatedUser(strConnString);
            string userName = UserSession.GetDisplayName(user);

            lblGreeting.Text = "Hola, " + HttpUtility.HtmlEncode(userName);
        }

        /// <summary>
        /// Fills the library and the cards grid with the songs of TBL_SONG.
        /// </summary>
        private void LoadSongs()
        {
            try
            {
                List<EntityLayer.PoliMusicV3.Song> songs = new BLL.PoliMusicV3.Song(strConnString).GetAll();
                foreach (EntityLayer.PoliMusicV3.Song song in songs)
                {
                    song.SongPath = ResolveSongPath(song.SongPath);
                }

                rptSongs.DataSource = songs;
                rptSongs.DataBind();
                rptLibrary.DataSource = songs;
                rptLibrary.DataBind();

                lblSongCount.Text = songs.Count.ToString();
                lblLibraryCount.Text = songs.Count.ToString();
                pnlEmpty.Visible = (songs.Count == 0);
                lblMessage.Visible = false;
            }
            catch (Exception ex)
            {
                lblMessage.Text = "No se pudo cargar la lista de canciones: " + HttpUtility.HtmlEncode(ex.Message);
                lblMessage.Visible = true;
                pnlEmpty.Visible = true;
            }
        }

        /// <summary>
        /// Turns the SONG_PATH column (stored as ~/songFiles/file.mp3) into a
        /// URL that the browser can use.
        /// </summary>
        private string ResolveSongPath(string songPath)
        {
            if (string.IsNullOrEmpty(songPath))
            {
                return string.Empty;
            }
            songPath = songPath.Trim();
            if (songPath.StartsWith("~"))
            {
                return ResolveUrl(songPath);
            }
            if (songPath.StartsWith("/") || songPath.IndexOf("://") > -1)
            {
                return songPath;
            }
            return ResolveUrl("~/" + songPath);
        }
    }
}
