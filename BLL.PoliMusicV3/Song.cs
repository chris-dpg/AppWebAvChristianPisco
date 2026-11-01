using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace BLL.PoliMusicV3
{
    /// <summary>
    /// Business logic layer for the songs: validates the data and calls the DAL.
    /// </summary>
    public class Song
    {
        private string strConnectionString;
        public Song(string strConnString)
        {
            strConnectionString = strConnString;
        }

        public int Save(EntityLayer.PoliMusicV3.Song song)
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).Save(song);
        }

        public DataTable Read()
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).Read();
        }

        public DataTable ReadById(int idSong)
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).ReadById(idSong);
        }

        public int Update(EntityLayer.PoliMusicV3.Song song)
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).Update(song);
        }

        public int Delete(int idSong)
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).Delete(idSong);
        }

        public int IncrementPlays(int idSong)
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).IncrementPlays(idSong);
        }

        public int CheckExistSong(string songName)
        {
            return new DAL.PoliMusicV3.Song(strConnectionString).CheckExistSong(songName);
        }

        /// <summary>
        /// Returns the whole song catalog already mapped to entities.
        /// </summary>
        public List<EntityLayer.PoliMusicV3.Song> GetAll()
        {
            List<EntityLayer.PoliMusicV3.Song> songs = new List<EntityLayer.PoliMusicV3.Song>();
            DataTable dtSong = Read();
            foreach (DataRow row in dtSong.Rows)
            {
                songs.Add(new EntityLayer.PoliMusicV3.Song(
                    Convert.ToInt32(row["ID_SONG"]),
                    row["SONG_NAME"].ToString(),
                    row["SONG_PATH"].ToString(),
                    (row["PLAYS"] == DBNull.Value) ? 0 : Convert.ToInt32(row["PLAYS"])));
            }
            return songs;
        }

        public string ValidationsRequired(EntityLayer.PoliMusicV3.Song song)
        {
            if (song == null)
            {
                return "Song data is required!";
            }
            if (string.IsNullOrEmpty(song.SongName) || song.SongName.Trim() == string.Empty)
            {
                return "Song name is required!";
            }
            if (song.SongName.Length > 50)
            {
                return "Song name can not be longer than 50 characters!";
            }
            if (string.IsNullOrEmpty(song.SongPath) || song.SongPath.Trim() == string.Empty)
            {
                return "Song path is required!";
            }
            if (song.SongPath.Length > 255)
            {
                return "Song path can not be longer than 255 characters!";
            }
            return string.Empty;
        }

        public string ValidationsDuplicated(EntityLayer.PoliMusicV3.Song song)
        {
            if (CheckExistSong(song.SongName) != 0)
            {
                return "Song name already registered!";
            }
            return string.Empty;
        }

        public string ValidationsForSave(EntityLayer.PoliMusicV3.Song song)
        {
            string returnValue = ValidationsRequired(song);
            if (returnValue != string.Empty)
            {
                return returnValue;
            }
            return ValidationsDuplicated(song);
        }
    }

}
